import 'package:material_ui/material_ui.dart';
import 'package:milo/shared/widgets/icon_tile.dart';
import 'package:milo/widgetbook/sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookCategory buildCardsCategory() {
  return WidgetbookCategory(
    name: 'Cards',
    children: [
      WidgetbookComponent(
        name: 'IconTile',
        useCases: [
          WidgetbookUseCase(
            name: 'Configurable Category Tile',
            builder: (context) {
              final title = context.knobs.string(
                label: 'Title',
                initialValue: 'Notes & Reminders',
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Book',
              );
              return StoryCanvas(
                child: SizedBox(
                  width: 210,
                  height: 68,
                  child: IconTile(
                    item: CategoryItem(
                      icon: WidgetbookSampleData.iconOptions[iconName]!,
                      text: title,
                      route: '/notebook',
                    ),
                    onTap: () =>
                        showWidgetbookFeedback(context, 'Tapped $title'),
                    onLongPress: () =>
                        showWidgetbookFeedback(context, 'Long pressed $title'),
                  ),
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Long Label (Scrolling)',
            builder: (context) => StoryCanvas(
              child: SizedBox(
                width: 170,
                height: 68,
                child: IconTile(
                  item: WidgetbookSampleData.categories.last,
                  onTap: () => showWidgetbookFeedback(context, 'Calendar'),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
