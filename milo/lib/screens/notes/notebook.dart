import 'package:milo/atoms/scrolling_text.dart';
import 'package:milo/atoms/super_fab.dart';
import 'package:milo/atoms/icon_tile.dart';
import 'package:milo/atoms/new_folder_dialog.dart';
import 'package:milo/core/task.dart';
import 'package:milo/features/notes/task_cubit.dart';
import 'package:milo/atoms/audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:milo/screens/notes/live_transcription_page.dart';
import 'package:shimmer/shimmer.dart';

class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  static CategoryItem _folder(NotesFolder folder) => CategoryItem(
    icon: LucideIcons.folder,
    text: folder.name,
    route: '/notebook/folder/${folder.id}',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskCubit>().fetchTasks();
      context.read<TaskCubit>().fetchFolders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        centerTitle: true,
        elevation: 2,
        shape: Border(bottom: BorderSide(color: Colors.black, width: 2)),
      ),
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, taskState) {
          final tasks = taskState.tasks
              .where((task) => task.folderId == null)
              .toList(growable: false);
          final folders = taskState.folders
              .where((folder) => folder.parentId == null)
              .toList(growable: false);
          final isLoading = taskState.isLoading;
          final error = taskState.error;

          // Once notes are shown, refreshing keeps them on screen.
          if (isLoading && tasks.isEmpty) {
            return const _NotesSkeleton();
          }

          if (error != null && tasks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context.read<TaskCubit>().refreshTasks(),
                      icon: const Icon(LucideIcons.refreshCw),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              // Lets pull-to-refresh work when the list is short.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (error != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                if (taskState.folderError != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(
                            taskState.folderError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context
                                .read<TaskCubit>()
                                .fetchFolders(forceRefresh: true),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (taskState.isLoadingFolders && folders.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ),
                  )
                else if (folders.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: Text('No folders yet. Create one with +.'),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(8.0),
                    sliver: SliverGrid.count(
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: folders.map((folder) {
                        final item = _folder(folder);
                        return IconTile(
                          item: item,
                          onTap: () => context.push(item.route),
                          onLongPress: () => _renameFolder(folder),
                        );
                      }).toList(),
                    ),
                  ),
                const SliverToBoxAdapter(child: AudioWidget()),
                if (tasks.isEmpty)
                  const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No notes yet. Tap + to write one.'),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildTaskItem(context, tasks[index]),
                      childCount: tasks.length,
                    ),
                  ),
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
          FabAction(
            icon: const Icon(LucideIcons.mic),
            label: 'Record',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      LiveTranscriptionPage(dio: FlutterBetterAuth.dioClient),
                ),
              );
            },
          ),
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

  Widget _buildTaskItem(BuildContext context, Task task) {
    final extension = task.displayTitle.split('.').last;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Icon(getFileIcon(extension)),
        title: ScrollingText(
          text: task.displayTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        onTap: () {
          context.push('/notebook/note/${task.id}', extra: task);
        },
        onLongPress: () => _showTaskActions(task),
      ),
    );
  }

  Future<void> _createFolder() async {
    final name = await showNewFolderDialog(context);
    if (name == null || !mounted) return;
    try {
      await context.read<TaskCubit>().createFolder(name);
    } catch (error) {
      if (!mounted) return;
      _showMessage(error);
    }
  }

  IconData getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return LucideIcons.fileText;
      case 'xls':
      case 'xlsx':
      case 'csv':
        return LucideIcons.table2;
      case 'ppt':
      case 'pptx':
        return LucideIcons.presentation;
      default:
        return LucideIcons.asterisk;
    }
  }

  Future<void> _renameFolder(NotesFolder folder) async {
    final name = await showRenameFolderDialog(context, folder.name);
    if (!mounted || name == null || name == folder.name) return;

    try {
      await context.read<TaskCubit>().renameFolder(folder.id, name);
    } catch (error) {
      if (!mounted) return;
      _showMessage(error);
    }
  }

  Future<void> _showTaskActions(Task task) async {
    final move = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.drive_file_move_outlined),
          title: const Text('Move to folder'),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (move != true || !mounted) return;
    await _moveTask(task);
  }

  Future<void> _moveTask(Task task) async {
    final cubit = context.read<TaskCubit>();
    final folderId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Move note to folder'),
        children: [
          if (task.folderId != null)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, -1),
              child: const Text('Remove from folder'),
            ),
          ...cubit.state.folders.map(
            (folder) => SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, folder.id),
              child: Text(folder.name),
            ),
          ),
        ],
      ),
    );
    if (folderId == null || !mounted) return;

    try {
      await cubit.moveTaskToFolder(task.id, folderId == -1 ? null : folderId);
    } catch (error) {
      if (!mounted) return;
      _showMessage(error);
    }
  }

  Future<void> _refresh() async {
    final cubit = context.read<TaskCubit>();
    await Future.wait([
      cubit.refreshTasks(),
      cubit.fetchFolders(forceRefresh: true),
    ]);
  }

  void _showMessage(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
  }
}

/// Placeholder tiles shown while the first list of notes loads.
class _NotesSkeleton extends StatelessWidget {
  const _NotesSkeleton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Loading notes',
      child: Shimmer.fromColors(
        baseColor: colorScheme.surfaceContainerHighest,
        highlightColor: colorScheme.surfaceContainerLow,
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: 6,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: SizedBox(
              height: 68,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
