import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:milo/shared/widgets/my_app_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:milo/features/notes/widgets/note_format_bar.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.note, this.noteId, this.folderId});

  /// The note to edit, or null to create a new one (unless [noteId] is set).
  final Task? note;
  final int? noteId;
  final int? folderId;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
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
    final noteId = widget.noteId;
    if (noteId == null) return;
    setState(() {
      _isLoadingNote = true;
      _loadError = null;
    });
    try {
      final fetched = await context.read<TaskCubit>().fetchTask(noteId);
      if (!mounted) return;
      setState(() {
        _loadedNote = fetched;
        _initialBody = fetched.content;
        _task.text = fetched.title;
        _description.text = fetched.content ?? '';
        _isLoadingNote = false;
      });
      _taskFocus.requestFocus();
    } catch (error) {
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

    return Scaffold(
      appBar: MyAppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: const Icon(LucideIcons.save),
            onPressed: _isSaving || _isLoadingNote || _loadError != null
                ? null
                : _save,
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
          : Form(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24.0),
                          TextFormField(
                            focusNode: _taskFocus,
                            decoration: const InputDecoration(
                              hintText: 'Title',
                              hintStyle: TextStyle(
                                fontSize: 40,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                            ),
                            controller: _task,
                            style: const TextStyle(
                              fontSize: 40,
                            ), //for cursor size
                            maxLines: null,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                          const SizedBox(height: 30.0),
                          if (canEditBody)
                            NoteFormatBar(controller: _description),
                          SizedBox(
                            height: 150,
                            child: TextFormField(
                              enabled: canEditBody,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: canEditBody
                                    ? 'Enter description here...'
                                    : 'This note has rich content. Edit it on the web.',
                                hintStyle: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.grey,
                                ),
                              ),
                              controller: _description,
                              style: const TextStyle(
                                fontSize: 20,
                              ), //for cursor size
                              maxLines: null,
                              expands: true,
                              textInputAction: TextInputAction.newline,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ),
                          const SizedBox(height: 24.0),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      // body:Padding(
      // padding: const EdgeInsets.all(8.0),
      // child: TextField(
      //   controller: _task,
      //   maxLines: null,r
      //   expands: true,
      //   decoration: const InputDecoration(
      //     border: InputBorder.none,
      //     hintText: 'Enter description here...',
      //   ),
      //   style: const TextStyle(fontSize: 16),
      // ),
      // )
    );
  }
}
