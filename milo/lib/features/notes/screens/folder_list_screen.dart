import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/notes/widgets/new_folder_dialog.dart';
import 'package:milo/core/widgets/super_fab.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/cubit/note_lock_cubit.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';

class FolderList extends StatefulWidget {
  final int folderId;

  const FolderList({super.key, required this.folderId});

  @override
  State<FolderList> createState() => _FolderListState();
}

class _FolderListState extends State<FolderList> {
  final Set<int> _struckThroughNotes = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskCubit>()
        ..fetchTasks()
        ..fetchFolders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        NotesFolder? folder;
        for (final item in state.folders) {
          if (item.id == widget.folderId) {
            folder = item;
            break;
          }
        }
        final currentFolder = folder;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              currentFolder?.name ?? 'Folder',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            centerTitle: true,
            elevation: 2,
            shape: Border(bottom: BorderSide(color: Colors.black, width: 2)),
          ),
          body: _buildBody(state, currentFolder),
          floatingActionButton: SuperFab(
            expandIcon: const Icon(LucideIcons.plus),
            collapseIcon: const Icon(LucideIcons.x),
            actions: [
              FabAction(icon: const Icon(LucideIcons.mic), label: 'Record'),
              FabAction(icon: const Icon(LucideIcons.upload), label: 'Upload'),
              FabAction(
                icon: const Icon(LucideIcons.folderPlus),
                label: 'New Folder',
                onPressed: _createFolder,
              ),
              FabAction(
                icon: const Icon(LucideIcons.filePlus),
                label: 'New Note',
                onPressed: () => context.push(
                  '/notebook/addTask?folderId=${widget.folderId}',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(TaskState state, NotesFolder? folder) {
    final noteLockCubit = context.watch<NoteLockCubit>();

    if (state.isLoadingFolders && folder == null) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (state.folderError != null && folder == null) {
      return _ErrorMessage(
        message: state.folderError!,
        onRetry: () =>
            context.read<TaskCubit>().fetchFolders(forceRefresh: true),
      );
    }

    if (folder == null) {
      return const Center(child: Text('Folder not found.'));
    }

    final childFolders = state.folders
        .where((item) => item.parentId == widget.folderId)
        .toList(growable: false);
    final tasks = state.tasks
        .where((task) => task.folderId == widget.folderId)
        .toList(growable: false);
    if (state.isLoading && tasks.isEmpty && childFolders.isEmpty) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (state.error != null && tasks.isEmpty && childFolders.isEmpty) {
      return _ErrorMessage(
        message: state.error!,
        onRetry: () => context.read<TaskCubit>().refreshTasks(),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (childFolders.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final childFolder = childFolders[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: ListTile(
                      title: Text(
                        childFolder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18),
                      ),
                      leading: const Icon(LucideIcons.folder),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 15,
                      ),
                      onTap: () =>
                          context.push('/notebook/folder/${childFolder.id}'),
                    ),
                  );
                }, childCount: childFolders.length),
              ),
            ),
          if (state.error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  state.error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (tasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: state.isLoading
                    ? const CircularProgressIndicator.adaptive()
                    : Text(
                        childFolders.isEmpty
                            ? 'No notes or folders yet.'
                            : 'No notes in this folder yet.',
                        style: const TextStyle(fontSize: 20),
                      ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final task = tasks[index];
                final isStruckThrough = _struckThroughNotes.contains(task.id);

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: ListTile(
                    title: Text(
                      task.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        decoration: isStruckThrough
                            ? TextDecoration.lineThrough
                            : null,
                        decorationThickness: isStruckThrough ? 2 : null,
                      ),
                    ),
                    leading: const Icon(LucideIcons.asterisk),
                    trailing: noteLockCubit.isLocked(task.id)
                        ? const Icon(LucideIcons.lockKeyhole)
                        : null,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 15,
                    ),
                    onTap: () =>
                        context.push('/notebook/note/${task.id}', extra: task),
                    onLongPress: () {
                      setState(() {
                        if (!_struckThroughNotes.add(task.id)) {
                          _struckThroughNotes.remove(task.id);
                        }
                      });
                    },
                  ),
                );
              }, childCount: tasks.length),
            ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    final cubit = context.read<TaskCubit>();
    await Future.wait([
      cubit.refreshTasks(),
      cubit.fetchFolders(forceRefresh: true),
    ]);
  }

  Future<void> _createFolder() async {
    final name = await showNewFolderDialog(context);
    if (!mounted || name == null) return;

    try {
      await context.read<TaskCubit>().createFolder(
        name,
        parentId: widget.folderId,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(LucideIcons.refreshCw),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
