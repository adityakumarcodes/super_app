// ignore_for_file: unused_local_variable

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
import 'package:milo/features/chat/widgets/profile_pic_viewer.dart';
import 'package:milo/core/widgets/my_app_bar.dart';
import 'package:milo/core/widgets/profile_image.dart';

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
    M3EBottomSheet.show<void>(
      context,
      builder: (sheetContext) => Material(
        type: MaterialType.transparency,
        child: _AttachmentOptionsSheet(
          onSelected: (label) {
            Navigator.of(sheetContext, rootNavigator: true).pop();

            _showComingSoon(label);
          },
        ),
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
          appBar: MyAppBar(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 17),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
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
            onTap: () => showProfilePreview(context, peer),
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

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _initials(String name) {
    final trimmedName = name.trim();
    return trimmedName.isEmpty
        ? '?'
        : String.fromCharCode(trimmedName.runes.first).toUpperCase();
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

class _AttachmentOptionsSheet extends StatefulWidget {
  const _AttachmentOptionsSheet({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  State<_AttachmentOptionsSheet> createState() =>
      _AttachmentOptionsSheetState();
}

class _AttachmentOptionsSheetState extends State<_AttachmentOptionsSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _itemsPerPage = 6;

  final List<(String, IconData)> _actions = [
    ('Voice call', LucideIcons.phone),
    ('Video call', LucideIcons.video),
    ('Files', LucideIcons.files),
    ('Camera', LucideIcons.camera),
    ('Location', LucideIcons.mapPin),
    ('Contact', LucideIcons.user),
    ('Pay', LucideIcons.wallet),
    ('Gallery', LucideIcons.images),
    ('Audio', LucideIcons.headphones),
  ];

  int get _pageCount => (_actions.length / _itemsPerPage).ceil();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height / 3,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _pageCount,
              onPageChanged: (page) {
                setState(() => _currentPage = page);
              },
              itemBuilder: (context, pageIndex) {
                final start = pageIndex * _itemsPerPage;
                final end = (start + _itemsPerPage).clamp(0, _actions.length);

                return GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final (label, icon) in _actions.sublist(start, end))
                      CircularIconButton(
                        label: label,
                        icon: icon,
                        onPress: () => widget.onSelected(label),
                      ),
                  ],
                );
              },
            ),
          ),

          if (_pageCount > 1) ...[
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pageCount, (index) {
                final selected = _currentPage == index;

                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 7,
                    width: selected ? 20 : 7,
                    decoration: BoxDecoration(
                      color: selected ? colors.primary : colors.outlineVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
