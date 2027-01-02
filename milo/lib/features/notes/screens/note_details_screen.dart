import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/widgets/note_format_bar.dart';
import 'package:milo/features/notes/widgets/uibuilder.dart';

class NoteDetailsPage extends StatefulWidget {
  final int noteId;
  final Task? initialTask;

  const NoteDetailsPage({super.key, required this.noteId, this.initialTask});

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  late Future<Task> _details;

  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _details = _fetchDetails();
  }

  @override
  void didUpdateWidget(covariant NoteDetailsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.noteId != widget.noteId) {
      _cancelEditing();
      _details = _fetchDetails();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<Task> _fetchDetails({bool forceRefresh = false}) {
    return context.read<TaskCubit>().fetchTask(
      widget.noteId,
      forceRefresh: forceRefresh,
    );
  }

  void _retry() {
    setState(() {
      _details = _fetchDetails(forceRefresh: true);
    });
  }

  void _startEditing(Task task) {
    _titleController.text = task.title;
    _contentController.text = task.content ?? '';

    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _titleController.clear();
    _contentController.clear();

    if (_isEditing) {
      setState(() => _isEditing = false);
    }
  }

  Future<void> _save(Task task) async {
    final title = _titleController.text.trim();
    final body = _contentController.text;

    if (title.isEmpty && body.trim().isEmpty) {
      _showMessage('Add a title or some text first.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final saved = await context.read<TaskCubit>().updateTask(
        task.id,
        title: title,
        content: task.content == null ? null : body,
      );

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _isEditing = false;
        _details = SynchronousFuture(saved);
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Task>(
      future: _details,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        final task = snapshot.data ?? widget.initialTask;

        if (task == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: isLoading
                  ? const CircularProgressIndicator.adaptive()
                  : _DetailsError(error: snapshot.error, onRetry: _retry),
            ),
          );
        }

        return _buildPage(
          context,
          task,
          isLoading: isLoading,
          error: snapshot.error,
        );
      },
    );
  }

  Widget _buildPage(
    BuildContext context,
    Task task, {
    required bool isLoading,
    required Object? error,
  }) {
    final theme = Theme.of(context);
    final canEditBody = task.content != null;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            title: _isEditing
                ? TextField(
                    controller: _titleController,
                    maxLines: 1,
                    textInputAction: TextInputAction.next,
                    style: theme.textTheme.titleLarge,
                    decoration: const InputDecoration(
                      hintText: 'Untitled',
                      border: InputBorder.none,
                    ),
                  )
                : Text(
                    task.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
            actions: _isEditing
                ? [
                    IconButton(
                      tooltip: 'Cancel',
                      onPressed: _isSaving ? null : _cancelEditing,
                      icon: const Icon(LucideIcons.x),
                    ),
                    IconButton(
                      tooltip: 'Save',
                      onPressed: _isSaving ? null : () => _save(task),
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(LucideIcons.save),
                    ),
                    const SizedBox(width: 4),
                  ]
                : [
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: isLoading || error != null
                          ? null
                          : () => _startEditing(task),
                      icon: const Icon(LucideIcons.pen),
                    ),
                    IconButton(
                      tooltip: 'Search',
                      icon: const Icon(LucideIcons.search),
                      onPressed: () {},
                    ),
                    MenuAnchor(
                      alignmentOffset: const Offset(-160, 8),
                      menuChildren: [
                        MenuItemButton(
                          leadingIcon: const Icon(LucideIcons.heart),
                          onPressed: () {},
                          child: const Text('Add to favourites'),
                        ),
                        MenuItemButton(
                          leadingIcon: const Icon(LucideIcons.lock),
                          onPressed: () {},
                          child: const Text('Lock'),
                        ),
                        MenuItemButton(
                          leadingIcon: const Icon(LucideIcons.share2),
                          onPressed: () {},
                          child: const Text('Share'),
                        ),
                        const Divider(),
                        MenuItemButton(
                          leadingIcon: Icon(
                            LucideIcons.trash2,
                            color: theme.colorScheme.error,
                          ),
                          onPressed: _confirmDelete,
                          child: Text(
                            'Delete',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ],
                      builder: (context, controller, child) {
                        return IconButton(
                          tooltip: 'More options',
                          onPressed: () => controller.isOpen
                              ? controller.close()
                              : controller.open(),
                          icon: const Icon(LucideIcons.ellipsisVertical),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),

                if (isLoading)
                  const Center(child: CircularProgressIndicator.adaptive())
                else if (error != null)
                  _DetailsError(error: error, onRetry: _retry)
                else if (_isEditing) ...[
                  if (canEditBody)
                    TextField(
                      controller: _contentController,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: theme.textTheme.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: 'Start writing...',
                        border: InputBorder.none,
                      ),
                    )
                  else
                    Text(
                      'This note has rich content. Edit it on the web.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ] else ...[
                  if (task.coverUrl != null)
                    ImageWidget(imageUrl: task.coverUrl!),

                  const SizedBox(height: 16),

                  if (task.blocks.isNotEmpty)
                    UIBuilder(blocks: task.blocks)
                  else if (task.content?.isNotEmpty == true)
                    SelectableText(
                      task.content!,
                      style: theme.textTheme.bodyLarge,
                    ),
                ],

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),

      bottomNavigationBar: _isEditing && canEditBody
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: NoteFormatBar(controller: _contentController),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _confirmDelete() async {
    final theme = Theme.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete note?'),
          content: const Text('Are you sure you want to delete this note?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldDelete != true) return;

    final taskCubit = context.read<TaskCubit>();

    try {
      await taskCubit.deleteTask(widget.noteId);

      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/notebook');
      }
    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }
}

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final message =
        error?.toString().replaceFirst('Exception: ', '') ??
        'Could not load note details.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onErrorContainer),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(LucideIcons.refreshCw),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
