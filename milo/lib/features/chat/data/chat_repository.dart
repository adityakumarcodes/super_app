import 'dart:async';

import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/data/constants.dart';

/// Contract for chat persistence/realtime backends.
abstract class ChatRepository {
  String get currentUserId;
  List<ChatUsers> get initialUsers;
  List<ChatConversation> get initialConversations;
  Map<String, List<ChatMessage>> get initialMessages;

  Future<ChatMessage> sendMessage({
    required String clientMessageId,
    required String conversationId,
    required String text,
    String? replyToId,
  });
}

/// In-memory repository seeded from workspace contacts with simulated
/// idempotent sends and auto-replies.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({this.currentUserId = 'me'}) {
    _seed();
  }

  @override
  final String currentUserId;

  final List<ChatUsers> _users = [];
  final List<ChatConversation> _conversations = [];
  final Map<String, List<ChatMessage>> _messages = {};
  final Set<String> _acknowledgedClientIds = {};

  @override
  List<ChatUsers> get initialUsers => List.unmodifiable(_users);

  @override
  List<ChatConversation> get initialConversations =>
      List.unmodifiable(_conversations);

  @override
  Map<String, List<ChatMessage>> get initialMessages => {
    for (final entry in _messages.entries)
      entry.key: List.unmodifiable(entry.value),
  };

  @override
  Future<ChatMessage> sendMessage({
    required String clientMessageId,
    required String conversationId,
    required String text,
    String? replyToId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    _acknowledgedClientIds.add(clientMessageId);
    return ChatMessage(
      id: clientMessageId,
      conversationId: conversationId,
      senderId: currentUserId,
      messageContent: text,
      messageType: 'sender',
      sentAt: DateTime.now(),
      replyToId: replyToId,
      status: MessageStatus.sent,
    );
  }

  void _seed() {
    final now = DateTime.now();
    final roles = [
      'Product Lead',
      'Staff Engineer',
      'Design Systems',
      'Mobile Lead',
      'Backend Ops',
      'QA Lead',
      'Data Science',
      'Security',
    ];
    final presences = [
      Presence.online,
      Presence.online,
      Presence.away,
      Presence.online,
      Presence.offline,
      Presence.online,
      Presence.away,
      Presence.offline,
    ];

    for (var i = 0; i < chatUsers.length; i++) {
      final source = chatUsers[i];
      final id = 'user_${i + 1}';
      _users.add(
        source.copyWith(
          id: id,
          role: roles[i % roles.length],
          presence: presences[i % presences.length],
        ),
      );

      final convId = 'dm_$id';
      final baseTime = now.subtract(Duration(minutes: (i + 1) * 37));
      final thread = <ChatMessage>[
        if (i == 0) ...[
          ChatMessage(
            id: 'msg_${convId}_1',
            conversationId: convId,
            senderId: id,
            messageContent:
                'Hey! Have you seen the new Material 3 Expressive specs?',
            messageType: 'receiver',
            sentAt: now.subtract(const Duration(days: 1, hours: 3)),
          ),
          ChatMessage(
            id: 'msg_${convId}_2',
            conversationId: convId,
            senderId: currentUserId,
            messageContent: 'Yes, rolling them out to Milo Chat right now.',
            messageType: 'sender',
            sentAt: now.subtract(
              const Duration(days: 1, hours: 2, minutes: 50),
            ),
            status: MessageStatus.read,
            reactions: {
              ReactionKind.love: [id],
            },
          ),
        ],
        ChatMessage(
          id: 'msg_${convId}_last',
          conversationId: convId,
          senderId: id,
          messageContent: source.messageText,
          messageType: 'receiver',
          sentAt: baseTime,
        ),
      ];

      _messages[convId] = thread;
      _conversations.add(
        ChatConversation(
          id: convId,
          memberIds: [currentUserId, id],
          createdAt: baseTime.subtract(const Duration(days: 2)),
          unreadCount: i == 0 ? 2 : (i == 2 ? 1 : 0),
          isPinned: i == 0,
          lastMessage: thread.last,
        ),
      );
    }

    final groupId = 'group_milo_core';
    final groupTime = now.subtract(const Duration(minutes: 14));
    final groupMessages = [
      ChatMessage(
        id: 'msg_${groupId}_sys',
        conversationId: groupId,
        senderId: 'user_1',
        messageContent: 'Jane Russel created Milo Core',
        messageType: 'system',
        sentAt: now.subtract(const Duration(days: 1, hours: 5)),
        isSystem: true,
      ),
      ChatMessage(
        id: 'msg_${groupId}_1',
        conversationId: groupId,
        senderId: 'user_2',
        messageContent: 'API latency dropped by 40% after the last deploy.',
        messageType: 'receiver',
        sentAt: now.subtract(const Duration(hours: 2)),
        reactions: {
          ReactionKind.celebrate: ['user_1', currentUserId],
          ReactionKind.ship: ['user_3'],
        },
      ),
      ChatMessage(
        id: 'msg_${groupId}_2',
        conversationId: groupId,
        senderId: 'user_3',
        messageContent: 'Awesome, let us ship the release candidate today!',
        messageType: 'receiver',
        sentAt: groupTime,
        replyToId: 'msg_${groupId}_1',
      ),
    ];
    _messages[groupId] = groupMessages;
    _conversations.add(
      ChatConversation(
        id: groupId,
        title: 'Milo Core',
        topic: 'Architecture & releases',
        isGroup: true,
        memberIds: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4'],
        createdAt: now.subtract(const Duration(days: 5)),
        unreadCount: 3,
        isPinned: true,
        lastMessage: groupMessages.last,
      ),
    );
  }
}
