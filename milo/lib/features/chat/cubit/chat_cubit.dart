import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/data/chat_repository.dart';

/// A message hit returned when searching across all chat threads.
class ChatSearchHit {
  const ChatSearchHit({
    required this.conversation,
    required this.message,
  });

  final ChatConversation conversation;
  final ChatMessage message;
}

/// Immutable state for the Chat miniapp.
class ChatState {
  const ChatState({
    this.currentUserId = 'me',
    this.usersById = const {},
    this.conversations = const [],
    this.messagesByConversation = const {},
    this.typingByConversation = const {},
    this.drafts = const {},
    this.selectedConversationId,
    this.filter = ChatFilter.all,
    this.searchQuery = '',
    this.replyingTo,
    this.error,
  });

  final String currentUserId;
  final Map<String, ChatUsers> usersById;
  final List<ChatConversation> conversations;
  final Map<String, List<ChatMessage>> messagesByConversation;
  final Map<String, List<String>> typingByConversation;
  final Map<String, String> drafts;
  final String? selectedConversationId;
  final ChatFilter filter;
  final String searchQuery;
  final ChatMessage? replyingTo;
  final String? error;

  /// Conversations sorted with pinned threads first, then most recently active.
  List<ChatConversation> get sortedConversations {
    final list = [...conversations]
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return list;
  }

  /// Active workspace users (online or away) for the top presence strip.
  List<ChatUsers> get activeUsers => usersById.values
      .where(
        (user) =>
            user.id != currentUserId && user.presence != Presence.offline,
      )
      .toList(growable: false);

  ChatConversation? conversationById(String? id) {
    if (id == null) return null;
    for (final conv in conversations) {
      if (conv.id == id) return conv;
    }
    return null;
  }

  ChatConversation? get selectedConversation =>
      conversationById(selectedConversationId);

  String conversationTitle(ChatConversation conv) {
    if (conv.isGroup) {
      final title = conv.title?.trim() ?? '';
      return title.isEmpty ? 'Group Chat' : title;
    }
    final peer = peerFor(conv);
    return peer?.name ?? conv.title ?? 'Direct Message';
  }

  ChatUsers? peerFor(ChatConversation conv) {
    if (conv.isGroup) return null;
    for (final memberId in conv.memberIds) {
      if (memberId != currentUserId) {
        return usersById[memberId];
      }
    }
    return null;
  }

  List<ChatConversation> get filteredConversations {
    final query = searchQuery.trim().toLowerCase();
    return sortedConversations
        .where((conv) {
          switch (filter) {
            case ChatFilter.unread:
              if (conv.unreadCount == 0) return false;
            case ChatFilter.groups:
              if (!conv.isGroup) return false;
            case ChatFilter.pinned:
              if (!conv.isPinned) return false;
            case ChatFilter.all:
              break;
          }
          if (query.isEmpty) return true;
          final title = conversationTitle(conv).toLowerCase();
          final preview = conv.lastMessage?.messageContent.toLowerCase() ?? '';
          return title.contains(query) || preview.contains(query);
        })
        .toList(growable: false);
  }

  List<ChatSearchHit> get messageSearchHits {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final hits = <ChatSearchHit>[];
    for (final conv in sortedConversations) {
      final msgs = messagesByConversation[conv.id] ?? const [];
      for (final msg in msgs.reversed) {
        if (!msg.isSystem &&
            msg.messageContent.toLowerCase().contains(query)) {
          hits.add(ChatSearchHit(conversation: conv, message: msg));
        }
      }
    }
    return hits;
  }

  List<ChatMessage> messagesFor(String conversationId) =>
      messagesByConversation[conversationId] ?? const [];

  List<ChatUsers> typingUsersFor(String conversationId) => [
    for (final id in typingByConversation[conversationId] ?? const [])
      ?usersById[id],
  ];

  ChatState copyWith({
    Map<String, ChatUsers>? usersById,
    List<ChatConversation>? conversations,
    Map<String, List<ChatMessage>>? messagesByConversation,
    Map<String, List<String>>? typingByConversation,
    Map<String, String>? drafts,
    String? selectedConversationId,
    bool clearSelectedConversation = false,
    ChatFilter? filter,
    String? searchQuery,
    ChatMessage? replyingTo,
    bool clearReplyingTo = false,
    String? error,
    bool clearError = false,
  }) => ChatState(
    currentUserId: currentUserId,
    usersById: usersById ?? this.usersById,
    conversations: conversations ?? this.conversations,
    messagesByConversation:
        messagesByConversation ?? this.messagesByConversation,
    typingByConversation: typingByConversation ?? this.typingByConversation,
    drafts: drafts ?? this.drafts,
    selectedConversationId: clearSelectedConversation
        ? null
        : selectedConversationId ?? this.selectedConversationId,
    filter: filter ?? this.filter,
    searchQuery: searchQuery ?? this.searchQuery,
    replyingTo: clearReplyingTo ? null : replyingTo ?? this.replyingTo,
    error: clearError ? null : error ?? this.error,
  );
}

/// Manages conversations, threads, typing, reactions, drafts, and group info.
class ChatCubit extends Cubit<ChatState> {
  ChatCubit({ChatRepository? repository})
    : _repository = repository ?? FakeChatRepository(),
      super(const ChatState()) {
    _hydrate();
  }

  final ChatRepository _repository;
  final Map<String, Timer> _replyTimers = {};
  int _sequence = 0;

  void _hydrate() {
    final users = <String, ChatUsers>{
      for (final user in _repository.initialUsers) user.id: user,
    };
    final conversations = _repository.initialConversations;
    emit(
      ChatState(
        currentUserId: _repository.currentUserId,
        usersById: users,
        conversations: conversations,
        messagesByConversation: _repository.initialMessages,
        selectedConversationId:
            conversations.isNotEmpty ? conversations.first.id : null,
      ),
    );
  }

  void selectConversation(String conversationId) {
    final updated = [
      for (final conv in state.conversations)
        if (conv.id == conversationId && conv.unreadCount > 0)
          conv.copyWith(unreadCount: 0)
        else
          conv,
    ];
    emit(
      state.copyWith(
        conversations: updated,
        selectedConversationId: conversationId,
        clearReplyingTo: true,
      ),
    );
  }

  /// Opens an existing direct thread for [contact] or creates a new one.
  String openOrCreateDirectChat(ChatUsers contact) {
    final normalizedPhone = contact.phoneNumber?.trim();
    for (final conv in state.conversations) {
      if (conv.isGroup) continue;
      final peer = state.peerFor(conv);
      if (peer == null) continue;
      final sameId = contact.id.isNotEmpty && peer.id == contact.id;
      final samePhone =
          normalizedPhone != null &&
          normalizedPhone.isNotEmpty &&
          peer.phoneNumber == normalizedPhone;
      final sameName =
          peer.name.toLowerCase() == contact.name.toLowerCase();
      if (sameId || samePhone || sameName) {
        selectConversation(conv.id);
        return conv.id;
      }
    }

    final userId = contact.id.isNotEmpty
        ? contact.id
        : 'contact_${++_sequence}';
    final user = contact.copyWith(id: userId);
    final convId = 'dm_$userId';
    final conv = ChatConversation(
      id: convId,
      memberIds: [state.currentUserId, userId],
      createdAt: DateTime.now(),
    );

    emit(
      state.copyWith(
        usersById: {...state.usersById, userId: user},
        conversations: [conv, ...state.conversations],
        messagesByConversation: {
          ...state.messagesByConversation,
          convId: const [],
        },
        selectedConversationId: convId,
        clearReplyingTo: true,
      ),
    );
    return convId;
  }

  /// Creates a new group conversation and selects it.
  String createGroup({
    required String title,
    required List<String> memberIds,
  }) {
    final trimmed = title.trim();
    final convId = 'group_${DateTime.now().millisecondsSinceEpoch}';
    final allMembers = {state.currentUserId, ...memberIds}.toList();
    final systemMsg = ChatMessage(
      id: 'sys_${++_sequence}',
      conversationId: convId,
      senderId: state.currentUserId,
      messageContent: 'You created "$trimmed"',
      messageType: 'system',
      isSystem: true,
    );
    final conv = ChatConversation(
      id: convId,
      title: trimmed,
      isGroup: true,
      memberIds: allMembers,
      createdAt: DateTime.now(),
      lastMessage: systemMsg,
    );

    emit(
      state.copyWith(
        conversations: [conv, ...state.conversations],
        messagesByConversation: {
          ...state.messagesByConversation,
          convId: [systemMsg],
        },
        selectedConversationId: convId,
        clearReplyingTo: true,
      ),
    );
    return convId;
  }

  void setFilter(ChatFilter filter) => emit(state.copyWith(filter: filter));

  void setSearchQuery(String query) =>
      emit(state.copyWith(searchQuery: query));

  void setDraft(String conversationId, String text) {
    final next = {...state.drafts};
    if (text.isEmpty) {
      next.remove(conversationId);
    } else {
      next[conversationId] = text;
    }
    emit(state.copyWith(drafts: next));
  }

  void setReplyingTo(ChatMessage? message) {
    emit(
      message == null
          ? state.copyWith(clearReplyingTo: true)
          : state.copyWith(replyingTo: message),
    );
  }

  Future<void> sendMessage(String conversationId, String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final clientId =
        'client_${DateTime.now().microsecondsSinceEpoch}_${++_sequence}';
    final replyToId = state.replyingTo?.id;
    final optimistic = ChatMessage(
      id: clientId,
      conversationId: conversationId,
      senderId: state.currentUserId,
      messageContent: text,
      messageType: 'sender',
      sentAt: DateTime.now(),
      replyToId: replyToId,
      status: MessageStatus.sending,
    );

    final nextDrafts = {...state.drafts}..remove(conversationId);
    _appendOrUpdateMessage(
      conversationId,
      optimistic,
      drafts: nextDrafts,
      clearReplyingTo: true,
    );

    await _dispatchMessage(conversationId, optimistic);
  }

  Future<void> retryMessage(String conversationId, String messageId) async {
    final existing = state
        .messagesFor(conversationId)
        .where((m) => m.id == messageId)
        .firstOrNull;
    if (existing == null) return;

    final retrying = existing.copyWith(status: MessageStatus.sending);
    _appendOrUpdateMessage(conversationId, retrying);
    await _dispatchMessage(conversationId, retrying);
  }

  Future<void> _dispatchMessage(
    String conversationId,
    ChatMessage pending,
  ) async {
    try {
      final confirmed = await _repository.sendMessage(
        clientMessageId: pending.id,
        conversationId: conversationId,
        text: pending.messageContent,
        replyToId: pending.replyToId,
      );
      _appendOrUpdateMessage(conversationId, confirmed);
      _scheduleSimulatedReply(conversationId);
    } catch (_) {
      _appendOrUpdateMessage(
        conversationId,
        pending.copyWith(status: MessageStatus.failed),
      );
    }
  }

  void _scheduleSimulatedReply(String conversationId) {
    final conv = state.conversationById(conversationId);
    if (conv == null) return;
    final responders = conv.memberIds
        .where((id) => id != state.currentUserId)
        .toList();
    if (responders.isEmpty) return;

    final responderId = responders.first;
    _replyTimers[conversationId]?.cancel();
    _replyTimers['${conversationId}_typing']?.cancel();

    _setTyping(conversationId, responderId, isTyping: true);
    _replyTimers[conversationId] = Timer(
      const Duration(milliseconds: 1100),
      () {
        _setTyping(conversationId, responderId, isTyping: false);
        final reply = ChatMessage(
          id: 'reply_${DateTime.now().microsecondsSinceEpoch}_${++_sequence}',
          conversationId: conversationId,
          senderId: responderId,
          messageContent: 'Got it! Looks clean with M3 Expressive.',
          messageType: 'receiver',
          sentAt: DateTime.now(),
        );
        _appendOrUpdateMessage(conversationId, reply);
      },
    );
  }

  void _setTyping(
    String conversationId,
    String userId, {
    required bool isTyping,
  }) {
    final current = List<String>.of(
      state.typingByConversation[conversationId] ?? const <String>[],
    );
    if (isTyping) {
      if (!current.contains(userId)) current.add(userId);
    } else {
      current.remove(userId);
    }
    emit(
      state.copyWith(
        typingByConversation: {
          ...state.typingByConversation,
          conversationId: current,
        },
      ),
    );
  }

  void deleteMessage(String conversationId, String messageId) {
    final list = state
        .messagesFor(conversationId)
        .where((m) => m.id != messageId)
        .toList(growable: false);
    final updatedConversations = [
      for (final conv in state.conversations)
        if (conv.id == conversationId)
          conv.copyWith(
            lastMessage: () => list.isEmpty ? null : list.last,
          )
        else
          conv,
    ];
    emit(
      state.copyWith(
        conversations: updatedConversations,
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: list,
        },
      ),
    );
  }

  void toggleReaction(
    String conversationId,
    String messageId,
    ReactionKind kind,
  ) {
    final messages = state.messagesFor(conversationId);
    final updatedMessages = [
      for (final msg in messages)
        if (msg.id == messageId) _toggleReactionOn(msg, kind) else msg,
    ];
    emit(
      state.copyWith(
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: updatedMessages,
        },
      ),
    );
  }

  ChatMessage _toggleReactionOn(ChatMessage msg, ReactionKind kind) {
    final next = <ReactionKind, List<String>>{
      for (final entry in msg.reactions.entries) entry.key: [...entry.value],
    };
    final reactors = next[kind] ?? <String>[];
    if (!reactors.remove(state.currentUserId)) {
      reactors.add(state.currentUserId);
    }
    if (reactors.isEmpty) {
      next.remove(kind);
    } else {
      next[kind] = reactors;
    }
    return msg.copyWith(reactions: next);
  }

  void toggleMute(String conversationId) {
    emit(
      state.copyWith(
        conversations: [
          for (final conv in state.conversations)
            if (conv.id == conversationId)
              conv.copyWith(isMuted: !conv.isMuted)
            else
              conv,
        ],
      ),
    );
  }

  void togglePin(String conversationId) {
    emit(
      state.copyWith(
        conversations: [
          for (final conv in state.conversations)
            if (conv.id == conversationId)
              conv.copyWith(isPinned: !conv.isPinned)
            else
              conv,
        ],
      ),
    );
  }

  void renameGroup(String conversationId, String newTitle) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;

    final systemEvent = ChatMessage(
      id: 'sys_${++_sequence}',
      conversationId: conversationId,
      senderId: state.currentUserId,
      messageContent: 'You renamed the group to "$trimmed"',
      messageType: 'system',
      isSystem: true,
    );

    final updatedConversations = [
      for (final conv in state.conversations)
        if (conv.id == conversationId && conv.isGroup)
          conv.copyWith(title: trimmed, lastMessage: () => systemEvent)
        else
          conv,
    ];
    final currentMessages = state.messagesFor(conversationId);
    emit(
      state.copyWith(
        conversations: updatedConversations,
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: [...currentMessages, systemEvent],
        },
      ),
    );
  }

  void addMembers(String conversationId, List<String> userIds) {
    if (userIds.isEmpty) return;
    final conv = state.conversationById(conversationId);
    if (conv == null || !conv.isGroup) return;

    final nextMembers = {...conv.memberIds, ...userIds}.toList();
    final names = userIds
        .map((id) => state.usersById[id]?.name)
        .whereType<String>()
        .join(', ');
    final systemEvent = ChatMessage(
      id: 'sys_${++_sequence}',
      conversationId: conversationId,
      senderId: state.currentUserId,
      messageContent: 'You added $names',
      messageType: 'system',
      isSystem: true,
    );

    emit(
      state.copyWith(
        conversations: [
          for (final item in state.conversations)
            if (item.id == conversationId)
              item.copyWith(
                memberIds: nextMembers,
                lastMessage: () => systemEvent,
              )
            else
              item,
        ],
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: [...state.messagesFor(conversationId), systemEvent],
        },
      ),
    );
  }

  void removeMember(String conversationId, String userId) {
    final conv = state.conversationById(conversationId);
    if (conv == null || !conv.isGroup) return;

    if (userId == state.currentUserId) {
      final remaining = state.conversations
          .where((c) => c.id != conversationId)
          .toList(growable: false);
      emit(
        state.copyWith(
          conversations: remaining,
          selectedConversationId: state.selectedConversationId == conversationId
              ? (remaining.isNotEmpty ? remaining.first.id : null)
              : state.selectedConversationId,
          clearSelectedConversation:
              state.selectedConversationId == conversationId &&
              remaining.isEmpty,
        ),
      );
      return;
    }

    final nextMembers = conv.memberIds
        .where((id) => id != userId)
        .toList(growable: false);
    final name = state.usersById[userId]?.name ?? 'a member';
    final systemEvent = ChatMessage(
      id: 'sys_${++_sequence}',
      conversationId: conversationId,
      senderId: state.currentUserId,
      messageContent: 'You removed $name',
      messageType: 'system',
      isSystem: true,
    );

    emit(
      state.copyWith(
        conversations: [
          for (final item in state.conversations)
            if (item.id == conversationId)
              item.copyWith(
                memberIds: nextMembers,
                lastMessage: () => systemEvent,
              )
            else
              item,
        ],
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: [...state.messagesFor(conversationId), systemEvent],
        },
      ),
    );
  }

  void _appendOrUpdateMessage(
    String conversationId,
    ChatMessage message, {
    Map<String, String>? drafts,
    bool clearReplyingTo = false,
  }) {
    final current = state.messagesFor(conversationId);
    final index = current.indexWhere((m) => m.id == message.id);
    final nextMessages = index >= 0
        ? [
            for (var i = 0; i < current.length; i++)
              if (i == index) message else current[i],
          ]
        : [...current, message];

    final nextConversations = [
      for (final conv in state.conversations)
        if (conv.id == conversationId)
          conv.copyWith(lastMessage: () => nextMessages.last)
        else
          conv,
    ];

    emit(
      state.copyWith(
        conversations: nextConversations,
        messagesByConversation: {
          ...state.messagesByConversation,
          conversationId: nextMessages,
        },
        drafts: drafts,
        clearReplyingTo: clearReplyingTo,
      ),
    );
  }

  @override
  Future<void> close() {
    for (final timer in _replyTimers.values) {
      timer.cancel();
    }
    _replyTimers.clear();
    return super.close();
  }
}
