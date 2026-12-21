import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
    required this.onSubmitted,
    this.errorText,
  }) : assert(controllers.length == focusNodes.length);

  static const length = 6;

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(
            controllers.length,
            (index) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Semantics(
                  label: 'Digit ${index + 1} of ${controllers.length}',
                  child: TextField(
                    controller: controllers[index],
                    focusNode: focusNodes[index],
                    keyboardType: TextInputType.number,
                    textInputAction: index == controllers.length - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                    autofillHints: index == 0
                        ? const [AutofillHints.oneTimeCode]
                        : const [],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(controllers.length),
                    ],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLength: controllers.length,
                    onTap: () {
                      final controller = controllers[index];
                      controller.selection = TextSelection(
                        baseOffset: 0,
                        extentOffset: controller.text.length,
                      );
                    },
                    onChanged: (value) => _onChanged(index, value),
                    onSubmitted: (_) {
                      if (index == controllers.length - 1) onSubmitted();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      for (var offset = 0; index + offset < controllers.length; offset++) {
        final digit = offset < value.length ? value[offset] : '';
        controllers[index + offset].value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }

      final nextIndex = index + value.length;
      if (nextIndex < controllers.length) {
        focusNodes[nextIndex].requestFocus();
      } else {
        focusNodes.last.unfocus();
      }
    } else if (value.isNotEmpty && index < controllers.length - 1) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    onChanged(controllers.map((controller) => controller.text).join());
  }
}
