import 'package:material_ui/material_ui.dart';

/// Full-surface gesture handler over the video. Pure UI: it reports intent
/// through callbacks and owns only the ripple animation.
///
/// - Single tap: [onToggleControls].
/// - Double tap left/right third: [onSeekBack]/[onSeekForward] (with ripple);
///   center third: [onPlayPause].
/// - Vertical drag left half: brightness; right half: volume.
/// - Horizontal drag: scrub.
///
/// Drag axis is locked on the first move so vertical/horizontal never fight.
class GestureLayer extends StatefulWidget {
  const GestureLayer({
    required this.seekStepSeconds,
    required this.brightness,
    required this.volume,
    required this.onToggleControls,
    required this.onSeekBack,
    required this.onSeekForward,
    required this.onPlayPause,
    required this.onBrightness,
    required this.onVolume,
    required this.onScrubStart,
    required this.onScrubUpdate,
    required this.onScrubEnd,
    super.key,
  });

  final int seekStepSeconds;

  /// Read fresh at drag start so the gesture continues from the live value.
  final ValueGetter<double> brightness;
  final ValueGetter<double> volume;

  final VoidCallback onToggleControls;
  final VoidCallback onSeekBack;
  final VoidCallback onSeekForward;
  final VoidCallback onPlayPause;
  final ValueChanged<double> onBrightness;
  final ValueChanged<double> onVolume;
  final VoidCallback onScrubStart;
  final ValueChanged<Duration> onScrubUpdate;
  final VoidCallback onScrubEnd;

  @override
  State<GestureLayer> createState() => _GestureLayerState();
}

enum _Axis { undecided, vertical, horizontal }

class _GestureLayerState extends State<GestureLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  Offset _ripplePos = Offset.zero;
  String _rippleLabel = '';
  bool _rippleForward = true;

  _Axis _axis = _Axis.undecided;
  double _dragValue = 0;
  bool _dragLeftHalf = true;

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  void _onDoubleTapDown(TapDownDetails d, Size size) {
    final dx = d.localPosition.dx;
    final third = size.width / 3;

    if (dx < third) {
      widget.onSeekBack();
      _showRipple(d.localPosition, '-${widget.seekStepSeconds}', forward: false);
    } else if (dx > third * 2) {
      widget.onSeekForward();
      _showRipple(d.localPosition, '+${widget.seekStepSeconds}', forward: true);
    } else {
      widget.onPlayPause();
    }
  }

  void _showRipple(Offset pos, String label, {required bool forward}) {
    setState(() {
      _ripplePos = pos;
      _rippleLabel = label;
      _rippleForward = forward;
    });
    _ripple.forward(from: 0);
  }

  void _onDragStart(DragStartDetails d, Size size) {
    _axis = _Axis.undecided;
    _dragLeftHalf = d.localPosition.dx < size.width / 2;
  }

  void _onDragUpdate(DragUpdateDetails d, Size size) {
    if (_axis == _Axis.undecided) {
      final delta = d.delta;
      if (delta.distance < 1) return;
      _axis = delta.dx.abs() > delta.dy.abs() ? _Axis.horizontal : _Axis.vertical;
      if (_axis == _Axis.vertical) {
        _dragValue = _dragLeftHalf ? widget.brightness() : widget.volume();
      } else {
        widget.onScrubStart();
      }
    }

    if (_axis == _Axis.vertical) {
      // Drag up = increase; full height ≈ full range.
      _dragValue = (_dragValue - d.delta.dy / size.height).clamp(0.0, 1.0);
      if (_dragLeftHalf) {
        widget.onBrightness(_dragValue);
      } else {
        widget.onVolume(_dragValue);
      }
    } else {
      // Full width drag ≈ 120s of seek.
      final deltaSeconds = (d.delta.dx / size.width) * 120;
      widget.onScrubUpdate(Duration(milliseconds: (deltaSeconds * 1000).round()));
    }
  }

  void _onDragEnd() {
    if (_axis == _Axis.horizontal) widget.onScrubEnd();
    _axis = _Axis.undecided;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onToggleControls,
          onDoubleTapDown: (d) => _onDoubleTapDown(d, size),
          onDoubleTap: () {}, // required so onDoubleTapDown fires
          onVerticalDragStart: (d) => _onDragStart(d, size),
          onVerticalDragUpdate: (d) => _onDragUpdate(d, size),
          onVerticalDragEnd: (_) => _onDragEnd(),
          onHorizontalDragStart: (d) => _onDragStart(d, size),
          onHorizontalDragUpdate: (d) => _onDragUpdate(d, size),
          onHorizontalDragEnd: (_) => _onDragEnd(),
          child: AnimatedBuilder(
            animation: _ripple,
            builder: (context, _) {
              if (_ripple.isDismissed) return const SizedBox.expand();
              return CustomPaint(
                size: size,
                painter: _RipplePainter(center: _ripplePos, progress: _ripple.value, label: _rippleLabel, forward: _rippleForward),
              );
            },
          ),
        );
      },
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.center, required this.progress, required this.label, required this.forward});

  final Offset center;
  final double progress;
  final String label;
  final bool forward;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final radius = 40 + progress * 36;

    final circle = Paint()..color = Colors.white.withValues(alpha: 0.18 * opacity);
    canvas.drawCircle(center, radius, circle);

    final icon = forward ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded;
    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 26,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(canvas, center - Offset(iconPainter.width / 2, iconPainter.height + 2));

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, -6));
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.progress != progress || old.center != center;
}
