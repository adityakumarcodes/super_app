import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/data/chat_models.dart';

/// Material 3 Expressive message bubble supporting reply quotes, delivery
/// status, tap-to-retry on failed sends, and interactive icon reactions.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isSender,
    required this.time,
    this.senderName,
    this.replyAuthor,
    this.replyText,
    this.status = MessageStatus.sent,
    this.reactions = const {},
    this.currentUserId = 'me',
    this.onLongPress,
    this.onRetry,
    this.onReactionTap,
  });

  final String message;
  final bool isSender;
  final String time;
  final String? senderName;
  final String? replyAuthor;
  final String? replyText;
  final MessageStatus status;
  final Map<ReactionKind, List<String>> reactions;
  final String currentUserId;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final ValueChanged<ReactionKind>? onReactionTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasError = status.needsAttention;
    final bubbleColor = hasError
        ? colorScheme.errorContainer
        : isSender
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerHighest;

    final textColor = hasError
        ? colorScheme.onErrorContainer
        : isSender
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: isSender
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onLongPress: onLongPress,
          onTap: hasError ? onRetry : null,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.72,
            ),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(22),
                topRight: const Radius.circular(22),
                bottomLeft: Radius.circular(isSender ? 22 : 6),
                bottomRight: Radius.circular(isSender ? 6 : 22),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Column(
              crossAxisAlignment: isSender
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (senderName != null && !isSender) ...[
                  Text(
                    senderName!,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                if (replyText != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        left: BorderSide(color: colorScheme.primary, width: 3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (replyAuthor != null)
                          Text(
                            replyAuthor!,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        Text(
                          replyText!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
                Text(
                  message,
                  style: GoogleFonts.poppins(color: textColor, fontSize: 15.5),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      hasError ? 'Not sent · Tap to retry' : time,
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.75),
                        fontSize: 11.5,
                      ),
                    ),
                    if (isSender) ...[
                      const SizedBox(width: 4),
                      _statusIcon(textColor),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (reactions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final entry in reactions.entries)
                  _ReactionPill(
                    kind: entry.key,
                    count: entry.value.length,
                    selected: entry.value.contains(currentUserId),
                    onTap: () => onReactionTap?.call(entry.key),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _statusIcon(Color color) {
    final icon = switch (status) {
      MessageStatus.sending => LucideIcons.clock,
      MessageStatus.sent => LucideIcons.check,
      MessageStatus.read => LucideIcons.checkCheck,
      MessageStatus.failed ||
      MessageStatus.unconfirmed => LucideIcons.alertCircle,
    };
    return Icon(icon, size: 13, color: color.withValues(alpha: 0.85));
  }
}

class _ReactionPill extends StatelessWidget {
  const _ReactionPill({
    required this.kind,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final ReactionKind kind;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.secondaryContainer
              : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              kind.icon,
              size: 13,
              color: selected
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected
                    ? colorScheme.onSecondaryContainer
                    : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
