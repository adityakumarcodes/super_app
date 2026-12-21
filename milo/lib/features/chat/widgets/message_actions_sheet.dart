import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/data/chat_models.dart';

/// Opens a Material 3 Expressive bottom sheet for reacting to, replying to,
/// copying, retrying, or deleting [message].
Future<void> showMessageActionsSheet(
  BuildContext context, {
  required ChatMessage message,
  required ValueChanged<ReactionKind> onReact,
  required VoidCallback onReply,
  required VoidCallback onDelete,
  VoidCallback? onRetry,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return M3EBottomSheet.show<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final kind in ReactionKind.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: M3EIconButton(
                        tooltip: kind.label,
                        variant: M3EIconButtonVariant.tonal,
                        size: M3EIconButtonSize.md,
                        shape: M3EIconButtonShapeVariant.round,
                        width: M3EIconButtonWidth.defaultWidth,
                        icon: Icon(kind.icon),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          onReact(kind);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(LucideIcons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(sheetContext);
                onReply();
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.copy),
              title: const Text('Copy text'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.messageContent));
                Navigator.pop(sheetContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied message')),
                );
              },
            ),
            if (message.status.needsAttention && onRetry != null)
              ListTile(
                leading: Icon(LucideIcons.rotateCw, color: colorScheme.primary),
                title: const Text('Retry send'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onRetry();
                },
              ),
            ListTile(
              leading: Icon(LucideIcons.trash2, color: colorScheme.error),
              title: Text(
                'Delete message',
                style: TextStyle(color: colorScheme.error),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                onDelete();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
