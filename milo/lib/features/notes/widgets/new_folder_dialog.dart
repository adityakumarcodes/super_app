import 'package:material_ui/material_ui.dart';

Future<String?> showNewFolderDialog(BuildContext context) => _showFolderDialog(
  context,
  title: 'New folder',
  initialName: '',
  submitLabel: 'Create',
);

Future<String?> showRenameFolderDialog(
  BuildContext context,
  String currentName,
) => _showFolderDialog(
  context,
  title: 'Rename folder',
  initialName: currentName,
  submitLabel: 'Save',
);

Future<String?> _showFolderDialog(
  BuildContext context, {
  required String title,
  required String initialName,
  required String submitLabel,
}) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _FolderNameDialog(
      title: title,
      initialName: initialName,
      submitLabel: submitLabel,
    ),
  );
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

class _FolderNameDialog extends StatefulWidget {
  const _FolderNameDialog({
    required this.title,
    required this.initialName,
    required this.submitLabel,
  });

  final String title;
  final String initialName;
  final String submitLabel;

  @override
  State<_FolderNameDialog> createState() => _FolderNameDialogState();
}

class _FolderNameDialogState extends State<_FolderNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = TextButton.styleFrom(
      textStyle: Theme.of(context).textTheme.labelLarge,
    );

    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLength: 60,
        decoration: const InputDecoration(
          hintText: 'Enter folder name',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          style: buttonStyle,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: buttonStyle,
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}
