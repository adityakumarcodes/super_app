import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/app.dart';
import 'package:milo/app/not_found.dart';
import 'package:milo/features/settings/widgets/logo_shape.dart';
import 'package:milo/shared/widgets/circle_text.dart';
import 'package:milo/shared/widgets/profile_image.dart';
import 'package:milo/shared/widgets/scrolling_text.dart';
import 'package:milo/widgetbook/sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookCategory buildLayoutsCategory() {
  return WidgetbookCategory(
    name: 'Layouts',
    children: [
      WidgetbookComponent(
        name: 'CircleText',
        useCases: [
          WidgetbookUseCase(
            name: 'Rotating Ring with Avatar',
            builder: (context) => StoryCanvas(
              child: SizedBox(
                width: 260,
                height: 260,
                child: CircleText(
                  child: ProfileImage(
                    url: WidgetbookSampleData.chatUsers.first.imageURL,
                    width: 140,
                    height: 140,
                  ),
                ),
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'With Brand Logo',
            builder: (context) => const StoryCanvas(
              child: SizedBox(
                width: 260,
                height: 260,
                child: CircleText(
                  child: LogoShape(icon: LucideIcons.sparkles, size: 110),
                ),
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ProfileImage',
        useCases: [
          WidgetbookUseCase(
            name: 'Network & Fallback States',
            builder: (context) {
              final useFallback = context.knobs.boolean(
                label: 'Simulate Error / Empty URL',
                initialValue: false,
              );
              final size = context.knobs.double.slider(
                label: 'Size',
                initialValue: 88,
                min: 36,
                max: 160,
              );
              return StoryCanvas(
                child: ClipOval(
                  child: ProfileImage(
                    url: useFallback
                        ? ''
                        : WidgetbookSampleData.chatUsers.first.imageURL,
                    width: size,
                    height: size,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ScrollingText',
        useCases: [
          WidgetbookUseCase(
            name: 'Overflow Marquee vs Fits',
            builder: (context) {
              final text = context.knobs.string(
                label: 'Text',
                initialValue:
                    'Milo Super App · Notes, Chat, Calendar & Shop',
              );
              final boxWidth = context.knobs.double.slider(
                label: 'Container Width',
                initialValue: 180,
                min: 100,
                max: 420,
              );
              return StoryCanvas(
                child: Container(
                  width: boxWidth,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ScrollingText(
                    text: text,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Empty & Error States',
        useCases: [
          WidgetbookUseCase(
            name: 'MissingResourceScreen',
            builder: (context) => const MissingResourceScreen(
              title: 'Note',
              message: 'This note link is not valid or has been deleted.',
              actionLabel: 'Back to notes',
            ),
          ),
          WidgetbookUseCase(
            name: 'ErrorInfo (404 Block)',
            builder: (context) => StoryCanvas(
              child: ErrorInfo(
                title: 'Lost in Space!',
                description:
                    'The page you are looking for seems to be missing.',
                btnText: 'Back to home',
                press: () => showWidgetbookFeedback(context, 'Back to home'),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
