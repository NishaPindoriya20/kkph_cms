
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:marquee/marquee.dart';

/// A widget that shows text normally if it fits,
/// or as a scrolling marquee if it overflows.
///
/// Uses Flutter's actual [RenderParagraph] to detect overflow
/// instead of [TextPainter] estimates, ensuring accurate results
/// with all scripts including complex Gujarati conjuncts.
///
/// Example:
/// ```dart
/// MarqueeText(
///   text: 'ક્લોરપાયરીફોસ',
///   textStyle: TextStyle(fontSize: 16),
///   width: 80,
/// )
/// ```
class MarqueeText extends StatefulWidget {
  const MarqueeText({
    required this.text,
    required this.textStyle,
    required this.width,
    this.textAlign,
    this.marqueeVelocity = 30.0,
    this.marqueeBlankSpace = 10.0,
    this.marqueePauseAfterRound = const Duration(seconds: 2),
    super.key,
  });

  final String text;
  final TextStyle textStyle;
  final double width;
  final TextAlign? textAlign;

  /// Scrolling speed in pixels per second.
  final double marqueeVelocity;

  /// Blank space between the end and start of the scrolling text.
  final double marqueeBlankSpace;

  /// Pause duration after each complete scroll cycle.
  final Duration marqueePauseAfterRound;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText> {
  bool _needsMarquee = false;
  bool _hasChecked = false;
  final GlobalKey _textKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scheduleOverflowCheck();
  }

  @override
  void didUpdateWidget(MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.width != widget.width || oldWidget.textStyle != widget.textStyle) {
      // Properties changed — reset and re-check after next frame
      setState(() {
        _needsMarquee = false;
        _hasChecked = false;
      });
      _scheduleOverflowCheck();
    }
  }

  /// Schedules an overflow check after the current frame is rendered.
  void _scheduleOverflowCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOverflow();
    });
  }

  /// Inspects the actual [RenderParagraph] to determine if the text overflowed.
  void _checkOverflow() {
    if (!mounted) return;
    final renderObject = _textKey.currentContext?.findRenderObject();
    if (renderObject is RenderParagraph) {
      final didOverflow = renderObject.didExceedMaxLines;
      if (didOverflow != _needsMarquee || !_hasChecked) {
        setState(() {
          _needsMarquee = didOverflow;
          _hasChecked = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.text.trim().isEmpty) {
      return SizedBox(width: widget.width);
    }

    // Show marquee if overflow was detected
    if (_needsMarquee) {
      return SizedBox(
        width: widget.width,
        child: Marquee(
          text: widget.text,
          style: widget.textStyle,
          textDirection: widget.textAlign == TextAlign.right ? TextDirection.rtl : TextDirection.ltr,
          blankSpace: widget.marqueeBlankSpace,
          velocity: widget.marqueeVelocity,
          pauseAfterRound: widget.marqueePauseAfterRound,
        ),
      );
    }

    // Render text invisibly on the first frame to measure overflow,
    // then show it normally once the check is complete.
    return Opacity(
      opacity: _hasChecked ? 1.0 : 0.0,
      child: SizedBox(
        width: widget.width,
        child: Text(
          widget.text,
          key: _textKey,
          style: widget.textStyle,
          textAlign: widget.textAlign,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Helper function for backward compatibility.
///
/// Prefer using [MarqueeText] widget directly in new code.
Widget marqueeText({
  required String text,
  required TextStyle textStyle,
  required double width,
  TextAlign? textAlign,
}) {
  return MarqueeText(
    text: text,
    textStyle: textStyle,
    width: width,
    textAlign: textAlign,
  );
}
