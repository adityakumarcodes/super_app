import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/core/widgets/action_button.dart';
import 'package:milo_widgetbook/categories/screens_folder.dart';
import 'package:milo_widgetbook/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetbook/widgetbook.dart';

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
      'Screens',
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

  testWidgets('Mobile screen previews provide MaterialLocalizations', (
    tester,
  ) async {
    await tester.pumpWidget(
      Theme(
        data: ThemeData.light(),
        child: MobileScreenCanvas(
          child: Builder(
            builder: (context) =>
                Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets('Every mobile screen has a working sample preview', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await PreferencesService.load();
    final screens = buildScreensFolder(preferences);
    final components = [
      for (final folder in screens.children!.whereType<WidgetbookFolder>())
        ...folder.children!.whereType<WidgetbookComponent>(),
    ];

    expect(components, hasLength(26));
    expect(
      components.map((component) => component.name),
      containsAll([
        'AuthLoadingScreen',
        'LoginScreen',
        'HomeScreen',
        'CalendarScreen',
        'ChatScreen',
        'ChatDetailsScreen',
        'ContactPickerScreen',
        'ConversationInfoScreen',
        'NotebookScreen',
        'FolderScreen',
        'CreateNoteScreen',
        'EditNoteScreen',
        'NoteDetailsScreen',
        'ShopScreen',
        'ProductDetailsScreen',
        'CartScreen',
        'SocialScreen',
        'SettingsScreen',
        'ProfileScreen',
        'AppearanceScreen',
        'AppStoreScreen',
        'AppDetailsScreen',
        'AboutScreen',
        'LicensesScreen',
        'NotFoundScreen',
        'MissingResourceScreen',
      ]),
    );

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    for (final component in components) {
      await tester.pumpWidget(
        Theme(
          data: ThemeData.light(),
          child: Builder(builder: component.useCases.single.builder),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: component.name);
    }
  });
}
