import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:milo/core/widgets/my_app_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:milo/features/notes/widgets/note_format_bar.dart';
import 'package:milo/features/notes/cubit/note_lock_cubit.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key, this.note, this.noteId, this.folderId});

  /// The note to edit, or null to create a new one (unless [noteId] is set).
  final Task? note;
  final int? noteId;
  final int? folderId;

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  late final TextEditingController _task = TextEditingController(
    text: widget.note?.title,
  );
  final FocusNode _taskFocus = FocusNode();
  Task? _loadedNote;
  String? _initialBody;
  late final TextEditingController _description = TextEditingController();
  bool _isLoadingNote = false;
  String? _loadError;
  bool _isSaving = false;

  Task? get _activeNote => widget.note ?? _loadedNote;
  bool get _isEditing => _activeNote != null || widget.noteId != null;

  @override
  void initState() {
    super.initState();
    final initialNote = widget.note;
    if (initialNote != null) {
      if (context.read<NoteLockCubit>().isLocked(initialNote.id)) {
        _isLoadingNote = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _loadNote());
        return;
      }
      _initialBody = initialNote.content;
      _description.text = _initialBody ?? '';
    } else if (widget.noteId == null) {
      _initialBody = '';
    } else {
      _isLoadingNote = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadNote());
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _taskFocus.requestFocus();
    });
  }

  Future<void> _loadNote() async {
    final noteId = widget.noteId ?? widget.note?.id;
    if (noteId == null) return;
    setState(() {
      _isLoadingNote = true;
      _loadError = null;
    });
    final noteLockCubit = context.read<NoteLockCubit>();
    final taskCubit = context.read<TaskCubit>();
    try {
      if (noteLockCubit.isLocked(noteId) &&
          !await noteLockCubit.authenticateToOpen(noteId)) {
        throw Exception(
          'Authentication was canceled. The note remains locked.',
        );
      }
      final fetched = await taskCubit.fetchTask(noteId);
      if (!mounted) return;
      setState(() {
        _loadedNote = fetched;
        _initialBody = fetched.content;
        _task.text = fetched.title;
        _description.text = fetched.content ?? '';
        _isLoadingNote = false;
      });
      _taskFocus.requestFocus();
    } catch (error, stackTrace) {
      debugPrint(
        'Could not authenticate or load note for editing: $error\n$stackTrace',
      );
      if (!mounted) return;
      setState(() {
        _isLoadingNote = false;
        _loadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _task.dispose();
    _description.dispose();
    _taskFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _task.text.trim();
    final body = _description.text;
    if (title.isEmpty && body.trim().isEmpty) {
      _showMessage('Add a title or some text first.');
      return;
    }

    final tasks = context.read<TaskCubit>();
    final content = _initialBody == null ? null : body;
    final note = _activeNote;
    setState(() => _isSaving = true);
    try {
      final saved = note == null
          ? await tasks.createTask(
              title: title,
              content: body,
              folderId: widget.folderId,
            )
          : await tasks.updateTask(note.id, title: title, content: content);
      if (mounted) {
        if (context.canPop()) {
          context.pop(saved);
        } else {
          context.go('/notebook/note/${saved.id}', extra: saved);
        }
      }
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
    final canEditBody = _initialBody != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: MyAppBar(
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: 'Save',
              icon: const Icon(LucideIcons.save),
              onPressed: _isLoadingNote || _loadError != null ? null : _save,
            ),
        ],
      ),
      body: _isLoadingNote
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _loadNote,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _task,
                          focusNode: _taskFocus,
                          decoration: InputDecoration(
                            hintText: 'Title',
                            hintStyle: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            border: InputBorder.none,
                          ),
                          maxLines: 1,
                          textInputAction: TextInputAction.next,
                          style: theme.textTheme.headlineMedium,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 16),
                        if (canEditBody) ...[
                          TextField(
                            controller: _description,
                            decoration: const InputDecoration(
                              hintText: 'Start writing...',
                              border: InputBorder.none,
                            ),
                            style: theme.textTheme.bodyLarge,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                        ] else
                          Text(
                            'This note has rich content. Edit it on the web.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (canEditBody)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: NoteFormatBar(controller: _description),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
