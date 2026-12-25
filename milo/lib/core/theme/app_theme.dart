import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Shared Material 3 theme configuration and color tokens used across both the
/// Milo application and Widgetbook.
abstract final class AppTheme {
  static const Color defaultSeedColor = Colors.orange;

  static const List<Color> accentColors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
  ];

  static String accentLabel(Color color) {
    if (color == Colors.deepPurple) return 'Deep Purple';
    if (color == Colors.blue) return 'Blue';
    if (color == Colors.green) return 'Green';
    if (color == Colors.orange) return 'Orange';
    if (color == Colors.red) return 'Red';
    return 'Custom';
  }

  static ThemeData light([Color seedColor = defaultSeedColor]) =>
      build(seedColor: seedColor, brightness: Brightness.light);

  static ThemeData dark([Color seedColor = defaultSeedColor]) =>
      build(seedColor: seedColor, brightness: Brightness.dark);

  static ThemeData build({
    required Color seedColor,
    required Brightness brightness,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: seedColor,
      brightness: brightness,
      fontFamily: GoogleFonts.poppins().fontFamily,
    );
  }
}
