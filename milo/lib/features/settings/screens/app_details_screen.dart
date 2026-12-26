import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:milo/features/settings/widgets/logo_shape.dart';

enum StoreTab { about, review, offers }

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
  bool _isFavorite = false;
  StoreTab _selectedTab = StoreTab.about;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : LucideIcons.heart,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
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
            SizedBox(
              height: 96,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _installing
                      ? Column(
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
                              size: M3EButtonSize.md,
                              shape: M3EButtonShape.round,
                              style: M3EButtonStyle.outlined,
                              label: const Text('Cancel'),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    setState(() => _installing = true),
                                icon: const Icon(LucideIcons.download),
                                label: const Text('Install'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primary,
                                  foregroundColor: Theme.of(context)
                                      .colorScheme
                                      .onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Section selector
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<StoreTab>(
                segments: const [
                  ButtonSegment(value: StoreTab.about, label: Text('About')),
                  ButtonSegment(value: StoreTab.review, label: Text('Review')),
                  ButtonSegment(value: StoreTab.offers, label: Text('Offers')),
                ],
                selected: {_selectedTab},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() => _selectedTab = selection.first);
                },
              ),
            ),

            const SizedBox(height: 20),

            // Selected section content
            _buildTabContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    final tags = ['Rating', 'Report bug', 'Feature request'];

    return switch (_selectedTab) {
      StoreTab.about => const Text('About Milo'),
      StoreTab.review => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: tags.map((tag) {
          return M3EChip(
            label: tag,
            type: M3EChipType.suggestion,
            onPressed: () {},
          );
        }).toList(),
      ),
      StoreTab.offers => const Text('Coupons & offers'),
    };
  }
}
