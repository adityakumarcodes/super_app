import 'package:material_ui/material_ui.dart';
import 'package:milo/core/theme/app_theme.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookFolder buildFoundationsFolder() {
  return WidgetbookFolder(
    name: 'Foundations',
    children: [
      WidgetbookComponent(
        name: 'Colors',
        useCases: [
          WidgetbookUseCase(
            name: 'ColorScheme Tokens',
            builder: (context) {
              final scheme = Theme.of(context).colorScheme;
              final tokens = [
                ('primary', scheme.primary, scheme.onPrimary),
                (
                  'primaryContainer',
                  scheme.primaryContainer,
                  scheme.onPrimaryContainer,
                ),
                ('secondary', scheme.secondary, scheme.onSecondary),
                (
                  'secondaryContainer',
                  scheme.secondaryContainer,
                  scheme.onSecondaryContainer,
                ),
                ('tertiary', scheme.tertiary, scheme.onTertiary),
                ('surface', scheme.surface, scheme.onSurface),
                (
                  'surfaceContainerLow',
                  scheme.surfaceContainerLow,
                  scheme.onSurface,
                ),
                (
                  'surfaceContainerHighest',
                  scheme.surfaceContainerHighest,
                  scheme.onSurfaceVariant,
                ),
                ('error', scheme.error, scheme.onError),
                (
                  'errorContainer',
                  scheme.errorContainer,
                  scheme.onErrorContainer,
                ),
                ('outline', scheme.outline, scheme.surface),
                ('outlineVariant', scheme.outlineVariant, scheme.onSurface),
              ];

              return Scaffold(
                backgroundColor: Colors.transparent,
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accent Seed Palette',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final seed in AppTheme.accentColors)
                            Container(
                              width: 112,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: seed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                AppTheme.accentLabel(seed),
                                style: TextStyle(
                                  color: seed.computeLuminance() > 0.5
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Active ColorScheme',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final (name, bg, fg) in tokens)
                            Container(
                              width: 180,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                name,
                                style: TextStyle(
                                  color: fg,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Typography',
        useCases: [
          WidgetbookUseCase(
            name: 'TextTheme Scale (Poppins)',
            builder: (context) {
              final textTheme = Theme.of(context).textTheme;
              final styles = [
                ('displayLarge', textTheme.displayLarge),
                ('displayMedium', textTheme.displayMedium),
                ('headlineLarge', textTheme.headlineLarge),
                ('headlineMedium', textTheme.headlineMedium),
                ('headlineSmall', textTheme.headlineSmall),
                ('titleLarge', textTheme.titleLarge),
                ('titleMedium', textTheme.titleMedium),
                ('titleSmall', textTheme.titleSmall),
                ('bodyLarge', textTheme.bodyLarge),
                ('bodyMedium', textTheme.bodyMedium),
                ('bodySmall', textTheme.bodySmall),
                ('labelLarge', textTheme.labelLarge),
                ('labelMedium', textTheme.labelMedium),
                ('labelSmall', textTheme.labelSmall),
              ];

              return Scaffold(
                backgroundColor: Colors.transparent,
                body: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: styles.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, index) {
                    final (name, style) = styles[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$name · ${style?.fontSize?.toStringAsFixed(0) ?? '?'}px',
                          style: textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Milo Super App', style: style),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Spacing',
        useCases: [
          WidgetbookUseCase(
            name: 'Spacing Scale',
            builder: (context) {
              final scheme = Theme.of(context).colorScheme;
              const values = [4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0, 48.0];
              return Scaffold(
                backgroundColor: Colors.transparent,
                body: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: values.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final value = values[index];
                    return Row(
                      children: [
                        SizedBox(
                          width: 64,
                          child: Text('${value.toInt()} px'),
                        ),
                        Container(
                          width: value * 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: scheme.primary),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Shapes & Elevation',
        useCases: [
          WidgetbookUseCase(
            name: 'Border Radii',
            builder: (context) {
              final scheme = Theme.of(context).colorScheme;
              const radii = [4.0, 8.0, 12.0, 16.0, 22.0, 24.0, 50.0];
              return Scaffold(
                backgroundColor: Colors.transparent,
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final radius in radii)
                        Container(
                          width: 112,
                          height: 76,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(radius),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Text(
                            'r: ${radius.toInt()}',
                            style: TextStyle(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}
