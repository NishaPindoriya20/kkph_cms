import 'package:complain_management/widgets/video_player/format.dart';

import 'package:material_ui/material_ui.dart';

/// Bottom control row: scrub slider, time, speed, lock, fullscreen.
class BottomBar extends StatelessWidget {
  const BottomBar({
    required this.position,
    required this.duration,
    required this.progress,
    required this.speed,
    required this.accent,
    required this.isFullScreen,
    required this.onSeekTo,
    required this.onSeekStart,
    required this.onSeekEnd,
    required this.onSpeed,
    required this.onLock,
    required this.onFullScreen,
    super.key,
  });

  final Duration position;
  final Duration duration;
  final double progress;
  final double speed;
  final Color accent;
  final bool isFullScreen;
  final ValueChanged<double> onSeekTo;
  final VoidCallback onSeekStart;
  final VoidCallback onSeekEnd;
  final VoidCallback onSpeed;
  final VoidCallback onLock;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: accent,
              inactiveTrackColor: Colors.white30,
              thumbColor: Colors.white,
              overlayColor: Colors.white24,
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChangeStart: (_) => onSeekStart(),
              onChanged: onSeekTo,
              onChangeEnd: (_) => onSeekEnd(),
            ),
          ),
          Row(
            children: [
              Text(
                '${formatDuration(position)} / ${formatDuration(duration)}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onSpeed,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white38),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(formatSpeed(speed), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.lock_open_rounded, color: Colors.white70, size: 22),
                onPressed: onLock,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              IconButton(
                icon: Icon(isFullScreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded, color: Colors.white70, size: 24),
                onPressed: onFullScreen,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
