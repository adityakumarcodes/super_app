import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/widgets/chat_input_bar.dart';
import 'package:milo/features/chat/widgets/chat_message_bubble.dart';
import 'package:milo/features/chat/widgets/circular_icon_button.dart';
import 'package:milo/features/chat/widgets/message_actions_sheet.dart';
import 'package:milo/features/chat/widgets/profile_photo_viewer.dart';
import 'package:milo/features/chat/widgets/typing_indicator.dart';
import 'package:milo/shared/widgets/profile_image.dart';

/// Thread view supporting direct and group chats, reply-to quotes, reactions,
/// typing indicators, date separators, system events, and saved drafts.
class ChatDetails extends StatefulWidget {
  const ChatDetails({
    super.key,
    this.contact,
    this.conversationId,
    this.embedded = false,
  });

  final ChatUsers? contact;
  final String? conversationId;
  final bool embedded;

  @override
  State<ChatDetails> createState() => _ChatDetailsState();
}

class _ChatDetailsState extends State<ChatDetails> {
  final TextEditingController _messageController = TextEditingController();
  String? _activeDraftConversationId;
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onComposerChanged);
  }

  @override
  void dispose() {
    _messageController.removeListener(_onComposerChanged);
    _messageController.dispose();
    super.dispose();
  }

  void _syncDraftFor(String conversationId, ChatState state) {
    if (_activeDraftConversationId == conversationId) return;
    _activeDraftConversationId = conversationId;
    final savedDraft = state.drafts[conversationId] ?? '';
    _messageController.value = TextEditingValue(
      text: savedDraft,
      selection: TextSelection.collapsed(offset: savedDraft.length),
    );
    _canSend = savedDraft.trim().isNotEmpty;
  }

  void _onComposerChanged() {
    final convId = _activeDraftConversationId;
    final text = _messageController.text;
    final canSend = text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() => _canSend = canSend);
    }
    if (convId != null) {
      context.read<ChatCubit>().setDraft(convId, text);
    }
  }

  void _handleSend(String conversationId) {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    _messageController.clear();
    setState(() => _canSend = false);
    context.read<ChatCubit>().sendMessage(conversationId, messageText);
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$feature will be available soon.')));
  }

  void _showAttachmentSheet() {
    final attachments = [
      ('Files', LucideIcons.folder),
      ('Camera', LucideIcons.camera),
      ('Gallery', LucideIcons.image),
      ('Audio', LucideIcons.headphones),
      ('Location', LucideIcons.pin),
      ('Contact', LucideIcons.user),
      ('Block', LucideIcons.ban),
      ('Delete chat', LucideIcons.trash2),
      ('Report', LucideIcons.thumbsDown),
    ];

    M3EBottomSheet.show<void>(
      context,
      builder: (sheetContext) => Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                for (final (label, icon) in attachments)
                  CircularIconButton(
                    label: label,
                    icon: icon,
                    onPress: () =>
                        Navigator.of(sheetContext, rootNavigator: true).pop(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showProfilePhoto(ChatUsers user, String? imageUrl) {
    final heroTag = 'chat-profile-${user.imageURL}';
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            ProfilePhotoViewer(
              imageURL: imageUrl ?? '',
              name: user.name,
              heroTag: heroTag,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final convId = widget.conversationId ?? state.selectedConversationId;
        final conv = state.conversationById(convId);
        if (conv == null) {
          return Scaffold(
            appBar: widget.embedded
                ? null
                : AppBar(leading: const BackButton()),
            body: const Center(child: Text('Select a conversation to start.')),
          );
        }

        _syncDraftFor(conv.id, state);
        final cubit = context.read<ChatCubit>();
        final title = state.conversationTitle(conv);
        final peer = state.peerFor(conv);
        final profileImageUrl = peer != null && peer.imageURL.isNotEmpty
            ? peer.imageURL
            : null;
        final conversationMessages = state.messagesFor(conv.id);
        final messagesById = {for (final m in conversationMessages) m.id: m};
        final typingUsers = state.typingUsersFor(conv.id);
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            elevation: 2,
            shape: Border(
              bottom: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
            ),
            automaticallyImplyLeading: !widget.embedded,
            leading: widget.embedded ? null : const BackButton(),
            title: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push(AppRoutes.chatInfo(conv.id)),
              child: Row(
                children: [
                  _buildHeaderAvatar(
                    context,
                    conv: conv,
                    peer: peer,
                    profileImageUrl: profileImageUrl,
                    title: title,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 17),
                        ),
                        Text(
                          conv.isGroup
                              ? '${conv.memberIds.length} members'
                              : (peer?.phoneNumber ??
                                    _presenceLabel(peer?.presence)),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _showComingSoon('Video call'),
                icon: const Icon(LucideIcons.video),
                tooltip: 'Video call',
              ),
              IconButton(
                onPressed: () => _showComingSoon('Voice call'),
                icon: const Icon(LucideIcons.phone),
                tooltip: 'Voice call',
              ),
              IconButton(
                onPressed: () => context.push(AppRoutes.chatInfo(conv.id)),
                icon: const Icon(LucideIcons.info),
                tooltip: 'Conversation info',
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: conversationMessages.isEmpty
                    ? Center(
                        child: Text(
                          'Start a conversation with $title',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        itemCount: conversationMessages.length,
                        itemBuilder: (context, index) {
                          final message = conversationMessages[index];
                          final prev = index > 0
                              ? conversationMessages[index - 1]
                              : null;
                          final showDateSeparator =
                              prev == null ||
                              !_isSameDay(prev.sentAt, message.sentAt);

                          return Column(
                            key: ValueKey(message.id),
                            children: [
                              if (showDateSeparator)
                                _DateSeparator(date: message.sentAt),
                              if (message.isSystem)
                                _SystemEventPill(text: message.messageContent)
                              else
                                _buildMessageRow(
                                  context,
                                  cubit: cubit,
                                  state: state,
                                  conv: conv,
                                  message: message,
                                  replyTarget: message.replyToId == null
                                      ? null
                                      : messagesById[message.replyToId],
                                ),
                            ],
                          );
                        },
                      ),
              ),
              TypingIndicator(typingUsers: typingUsers),
              if (state.replyingTo case final replyTarget?)
                _ReplyBanner(
                  author: replyTarget.isSender
                      ? 'You'
                      : (state.usersById[replyTarget.senderId]?.name ??
                            'Message'),
                  text: replyTarget.messageContent,
                  onCancel: () => cubit.setReplyingTo(null),
                ),
              ChatInputBar(
                controller: _messageController,
                onSend: () => _handleSend(conv.id),
                onAttach: _showAttachmentSheet,
                onVoice: () => _showComingSoon('Voice messages'),
                canSend: _canSend,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderAvatar(
    BuildContext context, {
    required ChatConversation conv,
    required ChatUsers? peer,
    required String? profileImageUrl,
    required String title,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    if (conv.isGroup) {
      return M3EShapeContainer.pill(
        width: 40,
        height: 40,
        color: colorScheme.secondaryContainer,
        child: Icon(
          LucideIcons.users,
          size: 20,
          color: colorScheme.onSecondaryContainer,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (profileImageUrl == null || peer == null)
          CircleAvatar(
            radius: 20,
            child: Text(peer?.initials ?? _initials(title)),
          )
        else
          GestureDetector(
            onTap: () => _showProfilePhoto(peer, profileImageUrl),
            child: Hero(
              tag: 'chat-profile-${peer.imageURL}',
              child: ClipOval(
                child: ProfileImage(
                  url: profileImageUrl,
                  width: 40,
                  height: 40,
                ),
              ),
            ),
          ),
        if (peer != null && peer.presence != Presence.offline)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              height: 12,
              width: 12,
              decoration: BoxDecoration(
                color: peer.presence == Presence.online
                    ? Colors.green
                    : Colors.amber,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMessageRow(
    BuildContext context, {
    required ChatCubit cubit,
    required ChatState state,
    required ChatConversation conv,
    required ChatMessage message,
    required ChatMessage? replyTarget,
  }) {
    final isSender = message.isSender;
    final senderName = conv.isGroup && !isSender
        ? state.usersById[message.senderId]?.name
        : null;
    final replyAuthor = replyTarget == null
        ? null
        : replyTarget.isSender
        ? 'You'
        : (state.usersById[replyTarget.senderId]?.name ?? 'Message');

    return Padding(
      padding: EdgeInsets.only(
        left: isSender ? 56 : 0,
        right: isSender ? 0 : 56,
        bottom: 10,
      ),
      child: Align(
        alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
        child: ChatMessageBubble(
          message: message.messageContent,
          isSender: isSender,
          time: DateFormat.Hm().format(message.sentAt),
          senderName: senderName,
          replyAuthor: replyAuthor,
          replyText: replyTarget?.messageContent,
          status: message.status,
          reactions: message.reactions,
          currentUserId: state.currentUserId,
          onRetry: message.status.needsAttention
              ? () => cubit.retryMessage(conv.id, message.id)
              : null,
          onReactionTap: (kind) =>
              cubit.toggleReaction(conv.id, message.id, kind),
          onLongPress: () => showMessageActionsSheet(
            context,
            message: message,
            onReact: (kind) => cubit.toggleReaction(conv.id, message.id, kind),
            onReply: () => cubit.setReplyingTo(message),
            onDelete: () => cubit.deleteMessage(conv.id, message.id),
            onRetry: message.status.needsAttention
                ? () => cubit.retryMessage(conv.id, message.id)
                : null,
          ),
        ),
      ),
    );
  }

  String _presenceLabel(Presence? presence) => switch (presence) {
    Presence.online => 'Online',
    Presence.away => 'Away',
    Presence.offline || null => 'Offline',
  };

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _initials(String name) {
    final trimmedName = name.trim();
    return trimmedName.isEmpty
        ? '?'
        : String.fromCharCode(trimmedName.runes.first).toUpperCase();
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    final label = switch (diff) {
      0 => 'Today',
      1 => 'Yesterday',
      _ => DateFormat('d MMM').format(date),
    };

    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _SystemEventPill extends StatelessWidget {
  const _SystemEventPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

class _ReplyBanner extends StatelessWidget {
  const _ReplyBanner({
    required this.author,
    required this.text,
    required this.onCancel,
  });

  final String author;
  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: colorScheme.primary, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to $author',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cancel reply',
            visualDensity: VisualDensity.compact,
            icon: const Icon(LucideIcons.x, size: 18),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
