import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  static const List<Color> accentColors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
  ];

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final navigationState = context.watch<NavigationCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(context, 'Display Theme', Icons.light_mode_outlined),
          const SizedBox(height: 16),
          _themeModePicker(context, themeState.mode),
          const SizedBox(height: 32),
          _sectionTitle(context, 'Accent Colour', Icons.palette_outlined),
          const SizedBox(height: 16),
          _accentColorPicker(context, themeState.color),
          const SizedBox(height: 32),
          _sectionTitle(context, 'Nav Layout', Icons.view_week_outlined),
          const SizedBox(height: 16),
          _navigationViewPicker(context, navigationState.view),
          const SizedBox(height: 32),
          _sectionTitle(context, 'Nav items', Icons.tune),
          _navigationItems(context, navigationState),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        M3EShapeContainer.pill(
          width: 32,
          height: 32,
          color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
          child: Icon(icon, size: 18, color: colorScheme.onSecondaryContainer),
        ),
        const SizedBox(width: 12),
        Text(title, style: theme.textTheme.titleMedium),
      ],
    );
  }

  Widget _themeModePicker(BuildContext context, ThemeMode mode) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_outlined),
            label: Text('Light'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_outlined),
            label: Text('Dark'),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (selection) => _saveSetting(
          context,
          () => context.read<ThemeCubit>().setThemeMode(selection.first),
        ),
      ),
    );
  }

  Widget _accentColorPicker(BuildContext context, Color currentColor) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: accentColors.map((color) {
        final isSelected = currentColor == color;

        return GestureDetector(
          onTap: () => _saveSetting(
            context,
            () => context.read<ThemeCubit>().setThemeColor(color),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: colorScheme.onSurface, width: 3)
                  : null,
            ),
            child: isSelected
                ? Icon(
                    Icons.check,
                    size: 20,
                    color: color.computeLuminance() > 0.5
                        ? Colors.black
                        : Colors.white,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _navigationViewPicker(BuildContext context, NavigationView view) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<NavigationView>(
        segments: const [
          ButtonSegment(
            value: NavigationView.navbar,
            icon: Icon(Icons.view_week_outlined),
            label: Text('Nav Bar'),
          ),
          ButtonSegment(
            value: NavigationView.gridView,
            icon: Icon(Icons.grid_view_outlined),
            label: Text('Grid View'),
          ),
        ],
        selected: {view},
        onSelectionChanged: (selection) => _saveSetting(
          context,
          () => context.read<NavigationCubit>().setView(selection.first),
        ),
      ),
    );
  }

  Widget _navigationItems(BuildContext context, NavigationState state) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: state.tabOrder.length,
      onReorderItem: (oldIndex, newIndex) => _saveSetting(
        context,
        () => context.read<NavigationCubit>().reorderTabs(oldIndex, newIndex),
      ),
      itemBuilder: (context, index) {
        final tab = state.tabOrder[index];

        return ListTile(
          key: ValueKey(tab),
          contentPadding: EdgeInsets.zero,
          leading: Icon(tab.icon),
          title: Text(tab.label),
          subtitle: tab.isRequired ? const Text('Always Visible') : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!tab.isRequired)
                Switch(
                  value: state.isTabVisible(tab),
                  onChanged: (visible) => _saveSetting(
                    context,
                    () => context.read<NavigationCubit>().setTabVisible(
                      tab,
                      visible,
                    ),
                  ),
                ),
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveSetting(
    BuildContext context,
    Future<void> Function() save,
  ) async {
    try {
      await save();
    } catch (error) {
      debugPrint('Failed to save app setting: $error');

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save setting. Try again.')),
      );
    }
  }
}
