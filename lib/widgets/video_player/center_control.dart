import 'package:material_ui/material_ui.dart';

/// Center play/pause button. Seeking is done by double-tapping the sides.
class CenterControls extends StatelessWidget {
  const CenterControls({required this.isPlaying, required this.onPlayPause, super.key});

  final bool isPlaying;
  final VoidCallback onPlayPause;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onPlayPause,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          // width: 68,
          // height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.2),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, key: ValueKey(isPlaying), color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}
