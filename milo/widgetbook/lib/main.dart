import 'package:material_ui/material_ui.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/core/theme/app_theme.dart';
import 'package:milo_widgetbook/categories/buttons_category.dart';
import 'package:milo_widgetbook/categories/cards_category.dart';
import 'package:milo_widgetbook/categories/features_folder.dart';
import 'package:milo_widgetbook/categories/foundations_folder.dart';
import 'package:milo_widgetbook/categories/layouts_category.dart';
import 'package:milo_widgetbook/categories/navigation_category.dart';
import 'package:widgetbook/widgetbook.dart';

/// Dedicated entry point for Milo's Widgetbook component catalog.
///
/// Run from this package with `flutter run -d chrome`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await PreferencesService.load();
  runApp(WidgetbookApp(preferences: preferences));
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key, required this.preferences});

  final PreferencesService preferences;

  @override
  Widget build(BuildContext context) {
    final orderedSeeds = [
      AppTheme.defaultSeedColor,
      ...AppTheme.accentColors.where(
        (color) => color != AppTheme.defaultSeedColor,
      ),
    ];

    return Widgetbook.material(
      directories: [
        WidgetbookFolder(
          name: 'UI',
          children: [
            buildFoundationsFolder(),
            WidgetbookFolder(
              name: 'Widgets',
              children: [
                buildButtonsCategory(),
                buildCardsCategory(),
                buildNavigationCategory(preferences),
                buildLayoutsCategory(),
              ],
            ),
          ],
        ),
        buildFeaturesFolder(preferences: preferences),
      ],
      addons: [
        ViewportAddon([
          IosViewports.iPhone13,
          Viewports.none,
          AndroidViewports.samsungGalaxyNote20,
          MacosViewports.macbookPro,
        ]),
        ThemeAddon<ThemeData>(
          themes: [
            for (final seed in orderedSeeds) ...[
              WidgetbookTheme(
                name: '${AppTheme.accentLabel(seed)} Light',
                data: AppTheme.light(seed),
              ),
              WidgetbookTheme(
                name: '${AppTheme.accentLabel(seed)} Dark',
                data: AppTheme.dark(seed),
              ),
            ],
          ],
          themeBuilder: (context, theme, child) {
            return Theme(
              data: theme,
              child: ScaffoldMessenger(
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor,
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyMedium!,
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
        TextScaleAddon(min: 1.0, max: 2.0),
        AlignmentAddon(),
      ],
    );
  }
}
