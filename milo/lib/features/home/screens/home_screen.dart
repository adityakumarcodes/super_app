import 'package:milo/shared/widgets/icon_tile.dart';
import 'package:milo/features/home/widgets/word_of_the_day.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

const settingsCategory = CategoryItem(
  icon: LucideIcons.bolt,
  text: 'Settings',
  route: '/settings',
);

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    // Access theme colors here to pass them down or rely on IconTile's internal theme access
    final colorScheme = Theme.of(context).colorScheme;
    final navigationState = context.watch<NavigationCubit>().state;
    final navigationView = navigationState.view;
    final showNavigationGrid = navigationView == NavigationView.gridView;
    final categories = [
      for (final tab in navigationState.visibleTabs)
        if (tab != NavigationTab.home)
          CategoryItem(icon: tab.icon, text: tab.label, route: tab.route),
    ];

    return Scaffold(
      key: _scaffoldKey,
      // Setting scaffold background ensures theme consistency
      backgroundColor: colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const WordOfTheDay(),
            if (showNavigationGrid)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                  ),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final item = categories[index];
                    return IconTile(
                      item: item,
                      onTap: () => context.go(item.route),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(settingsCategory.route),
        tooltip: 'Settings',
        child: const Icon(LucideIcons.bolt),
      ),
    );
  }
}

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tabs = context.watch<NavigationCubit>().state.visibleTabs;

    final currentIndex = tabs.indexWhere(
      (tab) => tab.index == navigationShell.currentIndex,
    );

    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.black, width: 2)),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex < 0
            ? tabs.indexOf(NavigationTab.home)
            : currentIndex,
        onDestinationSelected: (index) {
          final branchIndex = tabs[index].index;
          navigationShell.goBranch(
            branchIndex,
            initialLocation: branchIndex == navigationShell.currentIndex,
          );
        },
        backgroundColor: colorScheme.surface,
        elevation: 4,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          );
        }),
        destinations: tabs.map((tab) {
          return NavigationDestination(icon: Icon(tab.icon), label: tab.label);
        }).toList(),
      ),
    );
  }
}
