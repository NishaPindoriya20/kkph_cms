import 'package:material_ui/material_ui.dart';

/// Top control row: back button, optional source badge, title.
///
/// Brightness/volume live on vertical-drag gestures, so they are not here.
class TopBar extends StatelessWidget {
  const TopBar({required this.title, required this.isYoutube, required this.onBack, required this.isFullScreen, super.key});

  final String title;
  final bool isYoutube;
  final VoidCallback onBack;
  final bool isFullScreen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: onBack,
          ),
          if (isYoutube && isFullScreen) ...[const Icon(Icons.play_circle_fill, color: Colors.red, size: 16), const SizedBox(width: 6)],
        ],
      ),
    );
  }
}
