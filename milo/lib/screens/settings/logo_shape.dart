import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class LogoShape extends StatelessWidget {
  const LogoShape({required this.icon, required this.size, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return M3EShapeContainer(
      kind: M3EShapeKind.cookie12Sided,
      width: size,
      height: size,
      color: scheme.primaryContainer,
      child: Center(
        child: Icon(icon, size: size * .30, color: scheme.onPrimaryContainer),
      ),
    );
  }
}
