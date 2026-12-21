import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/settings/data/store_apps.dart';
import 'package:milo/shared/widgets/fab.dart';
import 'package:milo/features/settings/widgets/logo_shape.dart';

class AppStoreScreen extends StatelessWidget {
  const AppStoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Store')),
      floatingActionButton: Fab(
        tooltip: 'Search',
        icon: LucideIcons.search,
        onPressed: () {},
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
                for (final app in storeApps)
                  SizedBox(
                    width: itemWidth,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => context.push(
                        AppRoutes.settingsStoreApp(app.name),
                        extra: app,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Hero(
                              tag: app.name,
                              child: LogoShape(icon: app.icon, size: shapeSize),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              app.name,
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
