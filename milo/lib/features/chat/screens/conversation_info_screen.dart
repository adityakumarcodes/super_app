import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/core/widgets/my_app_bar.dart';
import 'package:milo/core/widgets/profile_image.dart';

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
            appBar: const MyAppBar(title: Text('Details')),
            body: const Center(child: Text('Conversation not found.')),
          );
        }

        final cubit = context.read<ChatCubit>();
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final title = state.conversationTitle(conv);
        final peer = state.peerFor(conv);

        return Scaffold(
          appBar: AppBar(),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    M3EShapeContainer.circle(
                      width: 100,
                      height: 100,
                      color: colors.primaryContainer,
                      child: conv.isGroup || (peer?.imageURL.isEmpty ?? true)
                          ? Icon(
                              conv.isGroup
                                  ? LucideIcons.users
                                  : LucideIcons.user,
                              size: 38,
                              color: colors.onPrimaryContainer,
                            )
                          : ClipOval(
                              child: ProfileImage(
                                url: peer!.imageURL,
                                width: 100,
                                height: 100,
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),
                    Text(title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      conv.isGroup
                          ? '${conv.memberIds.length} members'
                          : peer?.role ?? peer?.phoneNumber ?? 'Direct chat',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: IconButton.filledTonal(
                      onPressed: () {},
                      icon: const Icon(LucideIcons.phone),
                      tooltip: 'Voice call',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: IconButton.filledTonal(
                      onPressed: () {},
                      icon: const Icon(LucideIcons.video),
                      tooltip: 'Video call',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: colors.surfaceContainerLow,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(LucideIcons.flagTriangleRight),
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
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(LucideIcons.ban),
                      title: Text('Block $title'),
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(LucideIcons.trash2),
                      title: const Text('Clear chat'),
                      onTap: () {},
                    ),
                    if (conv.isGroup) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(LucideIcons.userRoundPen),
                        title: const Text('Rename group'),
                        onTap: () => _showRenameDialog(context, cubit, title),
                      ),
                    ],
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
                        style: theme.textTheme.titleMedium,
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
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: const Text('Y'),
                        ),
                        title: const Text('You'),
                        subtitle: const Text('Owner'),
                      ),
                      for (final id in conv.memberIds)
                        if (id != state.currentUserId &&
                            state.usersById[id] != null)
                          ListTile(
                            leading: state.usersById[id]!.imageURL.isEmpty
                                ? CircleAvatar(
                                    child: Text(state.usersById[id]!.initials),
                                  )
                                : ClipOval(
                                    child: ProfileImage(
                                      url: state.usersById[id]!.imageURL,
                                      width: 40,
                                      height: 40,
                                    ),
                                  ),
                            title: Text(state.usersById[id]!.name),
                            subtitle: Text(state.usersById[id]!.role),
                            trailing: IconButton(
                              tooltip: 'Remove ${state.usersById[id]!.name}',
                              icon: const Icon(LucideIcons.userMinus, size: 18),
                              onPressed: () => cubit.removeMember(conv.id, id),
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
                    style: TextStyle(color: colors.error),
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
    String title,
  ) async {
    final controller = TextEditingController(text: title);

    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename group'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Group name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (updated != null && updated.trim().isNotEmpty) {
      cubit.renameGroup(conversationId, updated.trim());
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
          (user) =>
              user.id != state.currentUserId &&
              !conv.memberIds.contains(user.id),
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
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: StatefulBuilder(
          builder: (context, setState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Add people',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final user in candidates)
                    CheckboxListTile(
                      value: selected.contains(user.id),
                      onChanged: (value) => setState(() {
                        value == true
                            ? selected.add(user.id)
                            : selected.remove(user.id);
                      }),
                      title: Text(user.name),
                      subtitle: Text(user.role),
                    ),
                  const SizedBox(height: 12),
                  M3EButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () => Navigator.pop(context, selected.toList()),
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
