import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/shared/widgets/my_app_bar.dart';
import 'package:milo/shared/widgets/profile_image.dart';

/// Material 3 Expressive details screen for a direct or group conversation.
class ConversationInfoScreen extends StatelessWidget {
  const ConversationInfoScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final conv = state.conversationById(conversationId);
        if (conv == null) {
          return Scaffold(
            appBar: const MyAppBar(title: 'Details'),
            body: const Center(child: Text('Conversation not found.')),
          );
        }

        final cubit = context.read<ChatCubit>();
        final colorScheme = Theme.of(context).colorScheme;
        final title = state.conversationTitle(conv);
        final peer = state.peerFor(conv);
        final members = [
          for (final id in conv.memberIds)
            if (id != state.currentUserId && state.usersById[id] != null)
              state.usersById[id]!,
        ];

        return Scaffold(
          appBar: MyAppBar(
            title: conv.isGroup ? 'Group Info' : 'Chat Info',
            actions: [
              if (conv.isGroup)
                IconButton(
                  tooltip: 'Rename group',
                  icon: const Icon(LucideIcons.pencil),
                  onPressed: () => _showRenameDialog(context, cubit, title),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    M3EShapeContainer.pill(
                      width: 88,
                      height: 88,
                      color: colorScheme.primaryContainer,
                      child: conv.isGroup || (peer?.imageURL.isEmpty ?? true)
                          ? Icon(
                              conv.isGroup
                                  ? LucideIcons.users
                                  : LucideIcons.user,
                              size: 38,
                              color: colorScheme.onPrimaryContainer,
                            )
                          : ClipOval(
                              child: ProfileImage(
                                url: peer!.imageURL,
                                width: 88,
                                height: 88,
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      conv.isGroup
                          ? '${conv.memberIds.length} members'
                          : (peer?.role ?? peer?.phoneNumber ?? 'Direct chat'),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(LucideIcons.pin),
                      title: const Text('Pin conversation'),
                      value: conv.isPinned,
                      onChanged: (_) => cubit.togglePin(conv.id),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(LucideIcons.bellOff),
                      title: const Text('Mute notifications'),
                      value: conv.isMuted,
                      onChanged: (_) => cubit.toggleMute(conv.id),
                    ),
                  ],
                ),
              ),
              if (conv.isGroup) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Members',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    M3EButton(
                      onPressed: () =>
                          _showAddMembersSheet(context, cubit, state, conv),
                      style: M3EButtonStyle.tonal,
                      size: M3EButtonSize.sm,
                      shape: M3EButtonShape.round,
                      child: const Text('Add people'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: const Text('Y'),
                        ),
                        title: const Text('You'),
                        subtitle: const Text('Owner'),
                      ),
                      for (final member in members)
                        ListTile(
                          leading: ClipOval(
                            child: member.imageURL.isNotEmpty
                                ? ProfileImage(
                                    url: member.imageURL,
                                    width: 40,
                                    height: 40,
                                  )
                                : CircleAvatar(child: Text(member.initials)),
                          ),
                          title: Text(member.name),
                          subtitle: Text(member.role),
                          trailing: IconButton(
                            tooltip: 'Remove ${member.name}',
                            icon: const Icon(LucideIcons.userMinus, size: 18),
                            onPressed: () =>
                                cubit.removeMember(conv.id, member.id),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                M3EButton(
                  onPressed: () {
                    cubit.removeMember(conv.id, state.currentUserId);
                    if (context.canPop()) context.pop();
                    if (context.canPop()) context.pop();
                  },
                  style: M3EButtonStyle.outlined,
                  size: M3EButtonSize.md,
                  shape: M3EButtonShape.round,
                  child: Text(
                    'Leave group',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    ChatCubit cubit,
    String currentTitle,
  ) async {
    final controller = TextEditingController(text: currentTitle);
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename group'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Group name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.trim().isNotEmpty) {
      cubit.renameGroup(conversationId, updated);
    }
  }

  Future<void> _showAddMembersSheet(
    BuildContext context,
    ChatCubit cubit,
    ChatState state,
    ChatConversation conv,
  ) async {
    final candidates = state.usersById.values
        .where(
          (u) => u.id != state.currentUserId && !conv.memberIds.contains(u.id),
        )
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Everyone is already in this group.')),
      );
      return;
    }

    final selected = <String>{};
    final picked = await M3EBottomSheet.show<List<String>>(
      context,
      builder: (sheetContext) => Material(
        type: MaterialType.transparency,
        child: StatefulBuilder(
          builder: (context, setModalState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add people',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  for (final user in candidates)
                    CheckboxListTile(
                      value: selected.contains(user.id),
                      onChanged: (value) => setModalState(() {
                        if (value == true) {
                          selected.add(user.id);
                        } else {
                          selected.remove(user.id);
                        }
                      }),
                      title: Text(user.name),
                      subtitle: Text(user.role),
                    ),
                  const SizedBox(height: 12),
                  M3EButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () => Navigator.of(
                            sheetContext,
                            rootNavigator: true,
                          ).pop(selected.toList()),
                    style: M3EButtonStyle.filled,
                    size: M3EButtonSize.md,
                    shape: M3EButtonShape.round,
                    child: const Text('Add selected'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (picked != null && picked.isNotEmpty) {
      cubit.addMembers(conversationId, picked);
    }
  }
}
