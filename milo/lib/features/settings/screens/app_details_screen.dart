import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/settings/widgets/logo_shape.dart';

class AppDetailsPage extends StatefulWidget {
  const AppDetailsPage({
    required this.name,
    required this.icon,
    required this.about,
    super.key,
  });

  final String name;
  final IconData icon;
  final String about;

  @override
  State<AppDetailsPage> createState() => _AppDetailsPageState();
}

class _AppDetailsPageState extends State<AppDetailsPage> {
  bool _installing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Hero(
              tag: widget.name,
              child: LogoShape(icon: widget.icon, size: 220),
            ),
            const SizedBox(height: 24),
            Text(
              widget.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.about,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            M3EChip(
              label: 'Productivity',
              type: M3EChipType.suggestion,
              onPressed: () {},
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 96,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _installing
                      ? Column(
                          key: const ValueKey('progress'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 220,
                              child: M3EProgressIndicator.linearWavy(
                                value: 0.60,
                                linearSize: M3EProgressIndicatorSize.s,
                                strokeWidth: 4,
                                trackStrokeWidth: 4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            M3EButton(
                              onPressed: () =>
                                  setState(() => _installing = false),
                              style: M3EButtonStyle.outlined,
                              size: M3EButtonSize.md,
                              shape: M3EButtonShape.square,
                              child: const Text('Cancel'),
                            ),
                          ],
                        )
                      : Row(
                          key: const ValueKey('install'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            M3EButton(
                              onPressed: () =>
                                  setState(() => _installing = true),
                              style: M3EButtonStyle.filled,
                              size: M3EButtonSize.md,
                              shape: M3EButtonShape.square,
                              child: const Text('Install'),
                            ),
                            const SizedBox(width: 12),
                            M3EIconButton(
                              icon: const Icon(
                                LucideIcons.heart,
                                color: Colors.red,
                              ),
                              onPressed: () {},
                              variant: M3EIconButtonVariant.tonal,
                              size: M3EIconButtonSize.md,
                              shape: M3EIconButtonShapeVariant.round,
                              width: M3EIconButtonWidth.defaultWidth,
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const Text(
              'TODO: About, Rating, Report issue, Request feature',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
