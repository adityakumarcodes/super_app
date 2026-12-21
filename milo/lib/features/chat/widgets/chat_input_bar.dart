import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/data/chat_models.dart';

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
  bool _showEmojiPicker = false;

  void _insertEmojiLabel(ReactionKind kind) {
    final token = '[${kind.label}] ';
    final current = widget.controller.text;
    final next = '$current$token';
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    setState(() => _showEmojiPicker = false);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_showEmojiPicker)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final kind in ReactionKind.values)
                      M3EIconButton(
                        tooltip: kind.label,
                        variant: M3EIconButtonVariant.tonal,
                        size: M3EIconButtonSize.sm,
                        shape: M3EIconButtonShapeVariant.round,
                        width: M3EIconButtonWidth.defaultWidth,
                        icon: Icon(kind.icon),
                        onPressed: () => _insertEmojiLabel(kind),
                      ),
                  ],
                ),
              ),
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
                        IconButton(
                          tooltip: 'Emoji',
                          icon: Icon(
                            _showEmojiPicker
                                ? LucideIcons.keyboard
                                : LucideIcons.smile,
                          ),
                          onPressed: () => setState(
                            () => _showEmojiPicker = !_showEmojiPicker,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            minLines: 1,
                            maxLines: 6,
                            decoration: const InputDecoration(
                              hintText: 'Message',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.fromLTRB(
                                4,
                                12,
                                4,
                                12,
                              ),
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
