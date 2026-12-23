import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Message composer with a 5-icon Lucide emoji/mood picker, attachment button,
/// and a morphing voice/send button.
class ChatInputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onVoice;
  final bool canSend;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onAttach,
    required this.onVoice,
    required this.canSend,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            minLines: 1,
                            maxLines: 6,
                            decoration: InputDecoration(
                              hintText: 'Type message...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Attach',
                          icon: const Icon(LucideIcons.paperclip),
                          onPressed: widget.onAttach,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  tooltip: widget.canSend ? 'Send' : 'Voice message',
                  iconSize: 22,
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: widget.canSend ? widget.onSend : widget.onVoice,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      widget.canSend ? Icons.send : Icons.mic,
                      key: ValueKey(widget.canSend),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
