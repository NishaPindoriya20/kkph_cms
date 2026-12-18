/// Formats a [Duration] as `m:ss`, or `h:mm:ss` when an hour or longer.
String formatDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');

  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}

/// Formats a playback speed multiplier, dropping a trailing `.0` (e.g. `1x`, `1.5x`).
String formatSpeed(double speed) {
  final text = speed == speed.roundToDouble() ? speed.toStringAsFixed(0) : speed.toString();
  return '${text}x';
}
