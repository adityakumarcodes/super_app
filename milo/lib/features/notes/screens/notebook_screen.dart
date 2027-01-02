import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/widgets/my_app_bar.dart';
import 'package:shimmer/shimmer.dart';

import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/cubit/note_lock_cubit.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/widgets/new_folder_dialog.dart';
import 'package:milo/core/widgets/icon_tile.dart';
import 'package:milo/core/widgets/scrolling_text.dart';
import 'package:milo/core/widgets/super_fab.dart';

class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  TaskCubit get cubit => context.read<TaskCubit>();
  final Set<int> _struckThroughNotes = {};

  @override
  void initState() {
    super.initState();
    cubit
      ..fetchTasks()
      ..fetchFolders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(title: Text('Notes')),
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          final tasks = state.tasks.where((t) => t.folderId == null).toList();
          final folders = state.folders
              .where((f) => f.parentId == null)
              .toList();

          if (state.isLoading && tasks.isEmpty) {
            return const _NotesSkeleton();
          }

          if (state.error != null && tasks.isEmpty) {
            return _error(state.error!);
          }

          return RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                cubit.refreshTasks(),
                cubit.fetchFolders(forceRefresh: true),
              ]);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (state.error != null) _message(state.error!),
                if (state.folderError != null)
                  _message(
                    state.folderError!,
                    retry: () => cubit.fetchFolders(forceRefresh: true),
                  ),
                _folders(state, folders),
                _notes(tasks),
                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            ),
          );
        },
      ),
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
            onPressed: () => context.push('/notebook/addTask'),
          ),
        ],
      ),
    );
  }

  // Folders

  Widget _folders(TaskState state, List<NotesFolder> folders) {
    if (state.isLoadingFolders && folders.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator.adaptive()),
        ),
      );
    }

    if (folders.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No folders yet. Create one with +.'),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(8),
      sliver: SliverGrid.count(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        children: folders.map((folder) {
          final item = CategoryItem(
            icon: LucideIcons.folder,
            text: folder.name,
            route: '/notebook/folder/${folder.id}',
          );

          return IconTile(
            item: item,
            onTap: () => context.push(item.route),
            onLongPress: () => _renameFolder(folder),
          );
        }).toList(),
      ),
    );
  }

  // Notes

  Widget _notes(List<Task> tasks) {
    if (tasks.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('No notes yet. Tap + to write one.')),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, index) => _note(tasks[index]),
        childCount: tasks.length,
      ),
    );
  }

  Widget _note(Task task) {
    final isStruckThrough = _struckThroughNotes.contains(task.id);
    final isLocked = context.watch<NoteLockCubit>().isLocked(task.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Theme.of(context).colorScheme.onSurface,
            width: 2,
          ),
        ),
        leading: const Icon(LucideIcons.asterisk),
        trailing: isLocked ? const Icon(LucideIcons.lock) : null,
        title: ScrollingText(
          text: task.displayTitle,
          style: TextStyle(
            fontSize: 18,
            decoration: isStruckThrough ? TextDecoration.lineThrough : null,
            decorationThickness: isStruckThrough ? 2 : null,
          ),
        ),
        onTap: () => context.push('/notebook/note/${task.id}', extra: task),
        onLongPress: () {
          setState(() {
            if (!_struckThroughNotes.add(task.id)) {
              _struckThroughNotes.remove(task.id);
            }
          });
        },
      ),
    );
  }

  // Actions

  Future<void> _createFolder() async {
    final name = await showNewFolderDialog(context);

    if (!mounted || name == null) return;

    await _run(() => cubit.createFolder(name));
  }

  Future<void> _renameFolder(NotesFolder folder) async {
    final name = await showRenameFolderDialog(context, folder.name);

    if (!mounted || name == null || name == folder.name) return;

    await _run(() => cubit.renameFolder(folder.id, name));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  // Messages

  Widget _error(String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error),
          TextButton(onPressed: cubit.refreshTasks, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _message(String message, {VoidCallback? retry}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            if (retry != null)
              TextButton(onPressed: retry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

// Loading placeholder

class _NotesSkeleton extends StatelessWidget {
  const _NotesSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.surfaceContainerLow,
      child: ListView.builder(
        itemCount: 6,
        padding: const EdgeInsets.all(12),
        itemBuilder: (_, _) => Container(
          height: 68,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}
