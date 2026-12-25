import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/features/home/screens/home_screen.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/shared/widgets/my_app_bar.dart';
import 'package:milo/widgetbook/sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookCategory buildNavigationCategory(PreferencesService preferences) {
  return WidgetbookCategory(
    name: 'Navigation',
    children: [
      WidgetbookComponent(
        name: 'MyAppBar',
        useCases: [
          WidgetbookUseCase(
            name: 'Default & Configurable',
            builder: (context) {
              final title = context.knobs.string(
                label: 'Title',
                initialValue: 'Notes',
              );
              final showActions = context.knobs.boolean(
                label: 'Show Actions',
                initialValue: true,
              );
              return Scaffold(
                appBar: MyAppBar(
                  title: Text(title),
                  actions: showActions
                      ? [
                          IconButton(
                            tooltip: 'Search',
                            icon: const Icon(LucideIcons.search),
                            onPressed: () => showWidgetbookFeedback(
                              context,
                              'Search tapped',
                            ),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            icon: const Icon(LucideIcons.settings),
                            onPressed: () => showWidgetbookFeedback(
                              context,
                              'Settings tapped',
                            ),
                          ),
                        ]
                      : null,
                ),
                body: Center(
                  child: Text(
                    'Screen content under MyAppBar',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'AppBottomNavigation',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive Tab Shell',
            builder: (context) {
              final showChat = context.knobs.boolean(
                label: 'Show Chat Tab',
                initialValue: true,
              );
              final showShop = context.knobs.boolean(
                label: 'Show Shop Tab',
                initialValue: true,
              );
              final showSocial = context.knobs.boolean(
                label: 'Show Social Tab',
                initialValue: true,
              );
              return _BottomNavPreview(
                preferences: preferences,
                showChat: showChat,
                showShop: showShop,
                showSocial: showSocial,
              );
            },
          ),
        ],
      ),
    ],
  );
}

class _BottomNavPreview extends StatefulWidget {
  const _BottomNavPreview({
    required this.preferences,
    required this.showChat,
    required this.showShop,
    required this.showSocial,
  });

  final PreferencesService preferences;
  final bool showChat;
  final bool showShop;
  final bool showSocial;

  @override
  State<_BottomNavPreview> createState() => _BottomNavPreviewState();
}

class _BottomNavPreviewState extends State<_BottomNavPreview> {
  late final NavigationCubit _navCubit = NavigationCubit(widget.preferences);
  late final GoRouter _router = GoRouter(
    initialLocation: NavigationTab.home.route,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Scaffold(
          body: navigationShell,
          bottomNavigationBar: AppBottomNavigation(
            navigationShell: navigationShell,
          ),
        ),
        branches: [
          for (final tab in NavigationTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.route,
                  builder: (context, state) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tab.icon, size: 36),
                        const SizedBox(height: 8),
                        Text(
                          '${tab.label} Branch',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    _syncTabs();
  }

  @override
  void didUpdateWidget(covariant _BottomNavPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showChat != widget.showChat ||
        oldWidget.showShop != widget.showShop ||
        oldWidget.showSocial != widget.showSocial) {
      _syncTabs();
    }
  }

  Future<void> _syncTabs() async {
    await _navCubit.setTabVisible(NavigationTab.chat, widget.showChat);
    await _navCubit.setTabVisible(NavigationTab.shop, widget.showShop);
    await _navCubit.setTabVisible(NavigationTab.social, widget.showSocial);
  }

  @override
  void dispose() {
    _router.dispose();
    _navCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _navCubit,
      child: Router.withConfig(config: _router),
    );
  }
}
