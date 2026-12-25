import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/shared/widgets/action_button.dart';
import 'package:milo/widgetbook.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('WidgetbookApp separates UI widgets and feature widgets', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await PreferencesService.load();

    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(WidgetbookApp(preferences: preferences));
    await tester.pumpAndSettle();

    for (final node in const [
      'UI',
      'Foundations',
      'Widgets',
      'Buttons',
      'Cards',
      'Navigation',
      'Layouts',
      'Features',
      'Auth',
      'Home',
      'Chat',
      'Notes',
      'Shop',
      'Settings',
    ]) {
      expect(find.text(node), findsOneWidget);
    }

    // Leaf component opens directly on tap and exposes its knobs.
    await tester.tap(find.text('ActionButton'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ActionButton),
        matching: find.text('Create Note'),
      ),
      findsOneWidget,
    );

    // Multi-use-case component exposes its variants.
    await tester.tap(find.text('Disabled State'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Disabled action'), findsOneWidget);

    // Let any real async font-load messages settle before teardown.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  });
}
