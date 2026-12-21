import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const details = [
    (Icons.badge_outlined, 'Full Name', 'Aditya Kumar'),
    (Icons.email_outlined, 'Email', 'ak19992017@gmail.com'),
    (Icons.phone_outlined, 'Phone', '+91 8658927977'),
    (Icons.cake_outlined, 'DOB', '2 June 2000'),
    (Icons.location_on_outlined, 'Location', 'Noida, UP'),
    (Icons.description_outlined, 'Bio', 'Trying new thing everyday'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (index, (icon, label, value)) in details.indexed) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: M3EShapeContainer.pill(
                width: 40,
                height: 40,
                color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
                child: Icon(icon, color: colorScheme.onSecondaryContainer),
              ),
              title: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              subtitle: Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            if (index < details.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
