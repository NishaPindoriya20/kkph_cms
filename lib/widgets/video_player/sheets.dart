import 'package:complain_management/widgets/video_player/format.dart';

import 'package:material_ui/material_ui.dart';

// ignore: avoid_classes_with_only_static_members
/// Bottom sheet for playback speed.
///
/// Brightness and volume are handled by vertical-drag gestures, so they have
/// no sheet here.
class PlayerSheets {
  static const List<double> speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  static Future<void> speed(
    BuildContext context, {
    required double current,
    required ValueChanged<double> onSelect,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Playback Speed',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            for (final speed in speeds)
              ListTile(
                title: Text(formatSpeed(speed), style: const TextStyle(color: Colors.white)),
                trailing: current == speed ? const Icon(Icons.check_rounded, color: Colors.greenAccent) : null,
                onTap: () {
                  onSelect(speed);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
