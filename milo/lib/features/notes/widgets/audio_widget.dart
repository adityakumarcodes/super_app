import 'package:audioplayers/audioplayers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/components/progress_indicators/m3e_progress_indicators.dart';
import 'package:material_ui/material_ui.dart';

class AudioWidget extends StatefulWidget {
  const AudioWidget({super.key});

  @override
  State<AudioWidget> createState() => _AudioWidgetState();
}

class _AudioWidgetState extends State<AudioWidget> {
  final AudioPlayer _player = AudioPlayer();
  Duration _duration = Duration.zero;
  bool isPlaying = false;
  double progress = 0;

  Future<void> _togglePlayback() async {
    if (isPlaying) {
      await _player.pause();
      return;
    }

    await _player.play(AssetSource('Minor_cause.mp3'));
  }

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => isPlaying = state == PlayerState.playing);
    });
    _player.onDurationChanged.listen((duration) {
      if (!mounted) return;
      setState(() => _duration = duration);
    });
    _player.onPositionChanged.listen((position) {
      if (!mounted) return;
      setState(() {
        progress = _duration.inMilliseconds == 0
            ? 0
            : position.inMilliseconds / _duration.inMilliseconds;
      });
    });
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        isPlaying = false;
        progress = 1;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            tileColor: colors.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Row(
                children: [
                  const Icon(LucideIcons.music2),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Midnight City',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        M3EProgressIndicator.linearWavy(
                          value: progress.clamp(0.0, 1.0),
                          linearSize: M3EProgressIndicatorSize.s,
                          strokeWidth: 4,
                          trackStrokeWidth: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _togglePlayback,
                    icon: Icon(
                      isPlaying ? LucideIcons.pause : LucideIcons.play,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _buildFileTile(context, 'Sample document.pdf', LucideIcons.fileText),
        _buildFileTile(context, 'Budget.xlsx', LucideIcons.table2),
        _buildFileTile(context, 'Presentation.pptx', LucideIcons.presentation),
      ],
    );
  }

  Widget _buildFileTile(BuildContext context, String fileName, IconData icon) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        tileColor: colors.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Icon(icon),
        title: Text(fileName),
      ),
    );
  }
}
