import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/screens/settings/details.dart';
import 'package:milo/screens/settings/logo_shape.dart';

class AppStoreScreen extends StatelessWidget {
  const AppStoreScreen({super.key});

  static const _apps = <(String, IconData, String)>[
    ('Notes', LucideIcons.bookOpen, 'One place for notes and ideas.'),
    (
      'Chat',
      LucideIcons.messageCircleMore,
      'Keep your team in the conversation.',
    ),
    (
      'Calcal',
      LucideIcons.calculator,
      'A simple calculator for everyday math.',
    ),
    ('Cally', LucideIcons.calendarRange, 'Keep track of dates and events.'),
    ('Social', LucideIcons.pyramid, 'Connecting with people and communities.'),
    ('Shop', LucideIcons.store, 'Turn your ideas into a business.'),
    ('Food', LucideIcons.utensils, 'Find food and dining experiences.'),
    ('Travel', LucideIcons.helicopter, 'Discover places and plan your trips.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Store')),
      floatingActionButton: M3EShapeContainer.square(
        width: 64,
        height: 64,
        color: Theme.of(context).colorScheme.primary,
        child: IconButton(
          tooltip: 'Search',
          icon: Icon(
            LucideIcons.search,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          onPressed: () {},
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 720
                ? 4
                : width >= 480
                ? 3
                : 2;
            const gap = 16.0;
            final itemWidth = (width - gap * (columns - 1)) / columns;
            final shapeSize = itemWidth < 160 ? 96.0 : 120.0;

            return Wrap(
              spacing: gap,
              runSpacing: 24,
              children: [
                for (final (name, icon, about) in _apps)
                  SizedBox(
                    width: itemWidth,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AppDetailsPage(
                            name: name,
                            icon: icon,
                            about: about,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Hero(
                              tag: name,
                              child: LogoShape(icon: icon, size: shapeSize),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
