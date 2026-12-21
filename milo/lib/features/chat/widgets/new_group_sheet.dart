import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/shared/widgets/profile_image.dart';

/// Opens a Material 3 Expressive bottom sheet to create a new group thread.
Future<({String title, List<String> memberIds})?> showNewGroupSheet(
  BuildContext context, {
  required List<ChatUsers> availableUsers,
}) {
  return M3EBottomSheet.show<({String title, List<String> memberIds})>(
    context,
    initialValue: M3EBottomSheetValue.expanded,
    builder: (sheetContext) => _NewGroupSheetBody(users: availableUsers),
  );
}

class _NewGroupSheetBody extends StatefulWidget {
  const _NewGroupSheetBody({required this.users});

  final List<ChatUsers> users;

  @override
  State<_NewGroupSheetBody> createState() => _NewGroupSheetBodyState();
}

class _NewGroupSheetBodyState extends State<_NewGroupSheetBody> {
  final _titleController = TextEditingController();
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _canCreate =>
      _titleController.text.trim().isNotEmpty && _selectedIds.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New Group',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Group name',
                  hintText: 'e.g. Design Sync',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Members (${_selectedIds.length} selected)',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  itemCount: widget.users.length,
                  itemBuilder: (context, index) {
                    final user = widget.users[index];
                    final selected = _selectedIds.contains(user.id);
                    return CheckboxListTile(
                      value: selected,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedIds.add(user.id);
                          } else {
                            _selectedIds.remove(user.id);
                          }
                        });
                      },
                      secondary: ClipOval(
                        child: user.imageURL.isNotEmpty
                            ? ProfileImage(
                                url: user.imageURL,
                                width: 40,
                                height: 40,
                              )
                            : CircleAvatar(child: Text(user.initials)),
                      ),
                      title: Text(user.name),
                      subtitle: Text(user.role),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              M3EButton(
                onPressed: _canCreate
                    ? () => Navigator.of(context, rootNavigator: true).pop((
                        title: _titleController.text.trim(),
                        memberIds: _selectedIds.toList(),
                      ))
                    : null,
                style: M3EButtonStyle.filled,
                size: M3EButtonSize.md,
                shape: M3EButtonShape.round,
                child: const Text('Create Group'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
