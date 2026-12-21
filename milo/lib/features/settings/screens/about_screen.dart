import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';

class AboutMiloPage extends StatelessWidget {
  const AboutMiloPage({super.key});

  static const _details = [
    (Icons.web_outlined, 'Frontend', 'Vite + TanStack Router'),
    (Icons.dns_outlined, 'Backend', 'NestJS + Prisma ORM'),
    (Icons.phone_android_outlined, 'Mobile', 'Flutter'),
    (Icons.storage_outlined, 'Database', 'Prisma Postgres'),
    (Icons.lock_outline, 'Authentication', 'Better Auth'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About Milo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                M3EShapeContainer.pill(
                  width: 72,
                  height: 72,
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                  child: Icon(
                    Icons.info_outline,
                    size: 36,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Milo', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text('Built with', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final (icon, label, value) in _details)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Icon(icon, color: colorScheme.onSurfaceVariant),
              title: Text(label),
              subtitle: Text(value),
            ),
          const Divider(height: 24, thickness: 1, color: Colors.black),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const Icon(Icons.description_outlined),
            title: const Text('Licenses'),
            subtitle: const Text('Open-source software licenses'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.settingsLicenses),
          ),
        ],
      ),
    );
  }
}
