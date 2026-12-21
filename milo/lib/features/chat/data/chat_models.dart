import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Online presence state for a chat participant.
enum Presence { online, away, offline }

/// Delivery state of an outgoing message.
enum MessageStatus {
  sending,
  sent,
  read,
  failed,
  unconfirmed;

  bool get needsAttention => this == failed || this == unconfirmed;
}

/// Theme-matched icon reactions (no emoji font required).
enum ReactionKind {
  like('Like', LucideIcons.thumbsUp),
  love('Love', LucideIcons.heart),
  celebrate('Celebrate', LucideIcons.partyPopper),
  ship('Ship', LucideIcons.rocket),
  looking('Looking', LucideIcons.eye),
  done('Done', LucideIcons.checkCheck);

  const ReactionKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Filter pills for the conversation list.
enum ChatFilter {
  all('All'),
  unread('Unread'),
  groups('Groups'),
  pinned('Pinned');

  const ChatFilter(this.label);

  final String label;
}

/// Participant in the workspace or from device contacts.
class ChatUsers {
  const ChatUsers({
    this.id = '',
    required this.name,
    required this.location,
    required this.messageText,
    required this.imageURL,
    required this.time,
    this.phoneNumber,
    this.role = 'Member',
    this.presence = Presence.offline,
  });

  final String id;
  final String name;
  final String location;
  final String messageText;
  final String imageURL;
  final String time;
  final String? phoneNumber;
  final String role;
  final Presence presence;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final picked = parts.length == 1 ? parts : [parts.first, parts.last];
    return picked
        .map((part) => String.fromCharCode(part.runes.first))
        .join()
        .toUpperCase();
  }

  ChatUsers copyWith({
    String? id,
    String? name,
    String? location,
    String? messageText,
    String? imageURL,
    String? time,
    String? phoneNumber,
    String? role,
    Presence? presence,
  }) => ChatUsers(
    id: id ?? this.id,
    name: name ?? this.name,
    location: location ?? this.location,
    messageText: messageText ?? this.messageText,
    imageURL: imageURL ?? this.imageURL,
    time: time ?? this.time,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    role: role ?? this.role,
    presence: presence ?? this.presence,
  );
}

/// A single message or system event in a conversation thread.
class ChatMessage {
  ChatMessage({
    String? id,
    this.conversationId = '',
    this.senderId = '',
    required this.messageContent,
    required this.messageType,
    DateTime? sentAt,
    this.replyToId,
    this.status = MessageStatus.sent,
    this.reactions = const {},
    this.isSystem = false,
  }) : id = id ?? '${DateTime.now().microsecondsSinceEpoch}',
       sentAt = sentAt ?? DateTime.now();

  final String id;
  final String conversationId;
  final String senderId;
  final String messageContent;
  final String messageType;
  final DateTime sentAt;
  final String? replyToId;
  final MessageStatus status;
  final Map<ReactionKind, List<String>> reactions;
  final bool isSystem;

  bool get isSender => messageType == 'sender';

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? messageContent,
    String? messageType,
    DateTime? sentAt,
    String? replyToId,
    bool clearReplyTo = false,
    MessageStatus? status,
    Map<ReactionKind, List<String>>? reactions,
    bool? isSystem,
  }) => ChatMessage(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    senderId: senderId ?? this.senderId,
    messageContent: messageContent ?? this.messageContent,
    messageType: messageType ?? this.messageType,
    sentAt: sentAt ?? this.sentAt,
    replyToId: clearReplyTo ? null : replyToId ?? this.replyToId,
    status: status ?? this.status,
    reactions: reactions ?? this.reactions,
    isSystem: isSystem ?? this.isSystem,
  );
}

/// A direct or group conversation thread.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.memberIds,
    required this.createdAt,
    this.title,
    this.topic,
    this.isGroup = false,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
    this.lastMessage,
  });

  final String id;
  final List<String> memberIds;
  final DateTime createdAt;
  final String? title;
  final String? topic;
  final bool isGroup;
  final int unreadCount;
  final bool isMuted;
  final bool isPinned;
  final ChatMessage? lastMessage;

  DateTime get updatedAt => lastMessage?.sentAt ?? createdAt;

  ChatConversation copyWith({
    List<String>? memberIds,
    String? title,
    String? topic,
    int? unreadCount,
    bool? isMuted,
    bool? isPinned,
    ChatMessage? Function()? lastMessage,
  }) => ChatConversation(
    id: id,
    memberIds: memberIds ?? this.memberIds,
    createdAt: createdAt,
    title: title ?? this.title,
    topic: topic ?? this.topic,
    isGroup: isGroup,
    unreadCount: unreadCount ?? this.unreadCount,
    isMuted: isMuted ?? this.isMuted,
    isPinned: isPinned ?? this.isPinned,
    lastMessage: lastMessage == null ? this.lastMessage : lastMessage(),
  );
}
