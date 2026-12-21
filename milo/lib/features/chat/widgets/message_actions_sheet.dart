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
    builder: (sheetContext) => Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final kind in ReactionKind.values)
                    IconButton.filledTonal(
                      tooltip: kind.label,
                      icon: Icon(kind.icon),
                      onPressed: () {
                        Navigator.of(sheetContext, rootNavigator: true).pop();
                        onReact(kind);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(LucideIcons.reply),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.of(sheetContext, rootNavigator: true).pop();
                  onReply();
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.copy),
                title: const Text('Copy text'),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: message.messageContent),
                  );
                  Navigator.of(sheetContext, rootNavigator: true).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied message')),
                  );
                },
              ),
              if (message.status.needsAttention && onRetry != null)
                ListTile(
                  leading: Icon(
                    LucideIcons.rotateCw,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Retry send'),
                  onTap: () {
                    Navigator.of(sheetContext, rootNavigator: true).pop();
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
                  Navigator.of(sheetContext, rootNavigator: true).pop();
                  onDelete();
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
