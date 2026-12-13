import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

class Fab extends StatelessWidget {
  const Fab({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 64,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return M3EShapeContainer.square(
      width: size,
      height: size,
      color: colorScheme.primary,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: colorScheme.onPrimary),
        onPressed: onPressed,
      ),
    );
  }
}
