import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoteFormatBar extends StatelessWidget {
  const NoteFormatBar({super.key, required this.controller});

  final TextEditingController controller;

  static final _prefix = RegExp(r'^(#{1,6} |[-] [[ xX]] |[-] |\d+[.)] )');

  static int _cursor(TextEditingValue value) =>
      value.selection.isValid ? value.selection.baseOffset : value.text.length;

  static TextEditingValue togglePrefix(TextEditingValue value, String prefix) {
    final text = value.text;
    final cursor = _cursor(value);
    final start = text.lastIndexOf('\n', cursor - 1) + 1;
    final current = _prefix.firstMatch(text.substring(start))?.group(0) ?? '';
    final replacement = current == prefix ? '' : prefix;

    final result = text.replaceRange(
      start,
      start + current.length,
      replacement,
    );

    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(
        offset: (cursor + replacement.length - current.length).clamp(
          start,
          result.length,
        ),
      ),
    );
  }

  static TextEditingValue insertDivider(TextEditingValue value) {
    final text = value.text;
    final cursor = _cursor(value);
    final insert = '${cursor > 0 && text[cursor - 1] != '\n' ? '\n' : ''}---\n';

    return TextEditingValue(
      text: text.replaceRange(cursor, cursor, insert),
      selection: TextSelection.collapsed(offset: cursor + insert.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: [
        _button(LucideIcons.heading1, 'Heading', '# '),
        _button(LucideIcons.list, 'Bulleted list', '- '),
        _button(LucideIcons.listOrdered, 'Numbered list', '1. '),
        _button(LucideIcons.listCheck, 'Checklist', '- [ ] '),
        IconButton(
          tooltip: 'Divider',
          onPressed: () => controller.value = insertDivider(controller.value),
          icon: const Icon(LucideIcons.separatorHorizontal),
        ),
      ],
    );
  }

  Widget _button(IconData icon, String tooltip, String prefix) {
    return IconButton(
      tooltip: tooltip,
      onPressed: () =>
          controller.value = togglePrefix(controller.value, prefix),
      icon: Icon(icon),
    );
  }
}
