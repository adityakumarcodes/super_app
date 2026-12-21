import 'package:milo/shared/constants.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/shared/widgets/profile_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/widgets/chat_input_bar.dart';
import 'package:milo/features/chat/widgets/chat_message_bubble.dart';
import 'package:milo/features/chat/widgets/circular_icon_button.dart';
import 'package:milo/features/chat/widgets/profile_photo_viewer.dart';

class ChatDetails extends StatefulWidget {
  const ChatDetails({super.key, this.contact});

  final ChatUsers? contact;

  @override
  State<ChatDetails> createState() => _ChatDetailsState();
}

class _ChatDetailsState extends State<ChatDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _contactMessages = [];
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_updateSendState);
  }

  @override
  void dispose() {
    _messageController.removeListener(_updateSendState);
    _messageController.dispose();
    super.dispose();
  }

  void _updateSendState() {
    final canSend = _messageController.text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() {
        _canSend = canSend;
      });
    }
  }

  void _handleSend() {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    setState(() {
      final conversationMessages = widget.contact == null
          ? messages
          : _contactMessages;
      conversationMessages.add(
        ChatMessage(messageContent: messageText, messageType: 'sender'),
      );
      _messageController.clear();
      _canSend = false;
    });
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
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GridView.count(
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
                      onPress: () => Navigator.pop(sheetContext),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfilePhoto(ChatUsers user, String? imageUrl) {
    final heroTag = 'chat-profile-${user.imageURL}';
    Navigator.of(context).push(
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
    final selectedIndex = context.watch<ChatCubit>().state.selectedIndex;
    final selectedUser = widget.contact ?? chatUsers[selectedIndex];
    final profileImageUrl = selectedUser.imageURL.isEmpty
        ? null
        : selectedUser.imageURL;
    final conversationMessages = widget.contact == null
        ? messages
        : _contactMessages;

    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 2,
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 2)),
        leading: const BackButton(),
        title: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Semantics(
                  button: profileImageUrl != null,
                  label: profileImageUrl != null
                      ? 'View ${selectedUser.name} profile photo'
                      : selectedUser.name,
                  child: profileImageUrl == null
                      ? CircleAvatar(
                          radius: 20,
                          child: Text(_initials(selectedUser.name)),
                        )
                      : GestureDetector(
                          onTap: () =>
                              _showProfilePhoto(selectedUser, profileImageUrl),
                          child: Hero(
                            tag: 'chat-profile-${selectedUser.imageURL}',
                            child: ClipOval(
                              child: ProfileImage(
                                url: profileImageUrl,
                                width: 40,
                                height: 40,
                              ),
                            ),
                          ),
                        ),
                ),
                if (widget.contact == null && selectedIndex % 3 == 0)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    selectedUser.name,
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                  if (selectedUser.phoneNumber case final phoneNumber?)
                    Text(
                      phoneNumber,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(LucideIcons.video),
            tooltip: 'Video call',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(LucideIcons.phone),
            tooltip: 'Voice call',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: conversationMessages.isEmpty && widget.contact != null
                ? Center(
                    child: Text(
                      'Start a conversation with ${selectedUser.name}',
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
                      final isSender = message.messageType == 'sender';
                      return Padding(
                        padding: EdgeInsets.only(
                          left: isSender ? 60 : 0,
                          right: isSender ? 0 : 60,
                          bottom: 12,
                        ),
                        child: Align(
                          alignment: isSender
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: ChatMessageBubble(
                            message: message.messageContent,
                            isSender: isSender,
                            time: DateFormat.Hm().format(DateTime.now()),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          ChatInputBar(
            controller: _messageController,
            onSend: _handleSend,
            onAttach: _showAttachmentSheet,
            onVoice: () => _showComingSoon('Voice messages'),
            canSend: _canSend,
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final trimmedName = name.trim();
    return trimmedName.isEmpty
        ? '?'
        : String.fromCharCode(trimmedName.runes.first).toUpperCase();
  }
}
