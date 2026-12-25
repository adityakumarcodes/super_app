import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/shared/widgets/action_button.dart';
import 'package:milo/shared/widgets/fab.dart';
import 'package:milo/shared/widgets/super_fab.dart';
import 'package:milo/widgetbook/sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookCategory buildButtonsCategory() {
  return WidgetbookCategory(
    name: 'Buttons',
    children: [
      WidgetbookComponent(
        name: 'ActionButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Default & Configurable',
            builder: (context) {
              final label = context.knobs.string(
                label: 'Label',
                initialValue: 'Create Note',
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Plus',
              );
              return StoryCanvas(
                child: ActionButton(
                  label: label,
                  icon: WidgetbookSampleData.iconOptions[iconName]!,
                  onPressed: () =>
                      showWidgetbookFeedback(context, 'ActionButton: $label'),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Fab',
        useCases: [
          WidgetbookUseCase(
            name: 'Expressive Square FAB',
            builder: (context) {
              final tooltip = context.knobs.string(
                label: 'Tooltip',
                initialValue: 'New Note',
              );
              final size = context.knobs.double.slider(
                label: 'Size',
                initialValue: 64,
                min: 44,
                max: 96,
              );
              final enabled = context.knobs.boolean(
                label: 'Enabled',
                initialValue: true,
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Plus',
              );
              return StoryCanvas(
                child: Fab(
                  icon: WidgetbookSampleData.iconOptions[iconName]!,
                  tooltip: tooltip,
                  size: size,
                  onPressed: enabled
                      ? () => showWidgetbookFeedback(context, 'FAB tapped')
                      : null,
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Disabled State',
            builder: (context) => const StoryCanvas(
              child: Fab(
                icon: LucideIcons.plus,
                tooltip: 'Disabled action',
                onPressed: null,
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SuperFab',
        useCases: [
          WidgetbookUseCase(
            name: 'Expandable Action Menu',
            builder: (context) {
              final position = context.knobs.object
                  .segmented<M3EFabMenuPosition>(
                    label: 'Position',
                    options: M3EFabMenuPosition.values,
                    initialOption: M3EFabMenuPosition.right,
                    labelBuilder: (value) => value.name,
                  );
              final size = context.knobs.object.segmented<M3EFabSize>(
                label: 'Size',
                options: M3EFabSize.values,
                initialOption: M3EFabSize.regular,
                labelBuilder: (value) => value.name,
              );
              final color = context.knobs.object.dropdown<M3EFabColor>(
                label: 'Color',
                options: M3EFabColor.values,
                initialOption: M3EFabColor.primary,
                labelBuilder: (value) => value.name,
              );

              return Scaffold(
                backgroundColor: Colors.transparent,
                body: Center(
                  child: Text(
                    'Tap the floating button below to expand actions',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                floatingActionButton: SuperFab(
                  position: position,
                  size: size,
                  color: color,
                  actions: [
                    FabAction(
                      icon: const Icon(LucideIcons.filePlus),
                      label: 'New Note',
                      onPressed: () =>
                          showWidgetbookFeedback(context, 'New Note'),
                    ),
                    FabAction(
                      icon: const Icon(LucideIcons.folderPlus),
                      label: 'New Folder',
                      onPressed: () =>
                          showWidgetbookFeedback(context, 'New Folder'),
                    ),
                    const FabAction(
                      icon: Icon(LucideIcons.scanText),
                      label: 'Scan Document',
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}
