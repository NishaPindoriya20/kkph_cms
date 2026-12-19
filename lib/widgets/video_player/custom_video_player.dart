import 'dart:async';

import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/video_player/bottom_bar.dart';
import 'package:complain_management/widgets/video_player/center_control.dart';
import 'package:complain_management/widgets/video_player/format.dart';
import 'package:complain_management/widgets/video_player/gesture_layer.dart';
import 'package:complain_management/widgets/video_player/sheets.dart';
import 'package:complain_management/widgets/video_player/side_indicator.dart';
import 'package:complain_management/widgets/video_player/source_resolver.dart';
import 'package:complain_management/widgets/video_player/top_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:screen_brightness/screen_brightness.dart';

import 'package:video_player/video_player.dart';
import 'package:volume_controller/volume_controller.dart';

/// A self-contained video player supporting direct MP4 URLs, assets, and
/// YouTube videos, with gesture controls, scrubbing, brightness/volume, and
/// fullscreen.
///
/// State strategy: discrete control state (controls visibility, lock, scrub,
/// indicator, error) lives in [State] and updates via [setState]; the frequent
/// playback values (position, isPlaying, buffering, speed) are read straight
/// off the [VideoPlayerController]'s own [ValueNotifier] via
/// [ValueListenableBuilder], so playback ticks rebuild only the small rows
/// that show them — not the whole tree.
///
/// Usage:
///   CustomVideoPlayer(videoUrl: 'https://example.com/video.mp4')
///   CustomVideoPlayer(videoAsset: 'assets/video.mp4')
///   CustomVideoPlayer(youtubeId: 'lHhRHHpAuYc') // id or full URL
class CustomVideoPlayer extends StatefulWidget {
  const CustomVideoPlayer({super.key, this.videoUrl, this.videoAsset, this.youtubeId, this.title});

  final String? videoUrl;
  final String? videoAsset;
  final String? youtubeId;
  final String? title;

  @override
  State<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments as Map<String, dynamic>? ?? {};

    return CupertinoPageRoute(
      builder: (_) => CustomVideoPlayer(videoUrl: args['videoUrl'] as String?, title: args['title'] as String?, youtubeId: args['youtubeId'] as String?, videoAsset: args['videoAsset'] as String?),
    );
  }
}

enum _Indicator { brightness, volume }

/// Mutually-exclusive screen phase. Replaces separate initialized/resolving/
/// error flags so impossible combinations can't be represented.
enum _Phase { resolving, loading, ready, error }

class _CustomVideoPlayerState extends State<CustomVideoPlayer> with SingleTickerProviderStateMixin {
  static const Duration _seekStep = Duration(seconds: 10);

  VideoPlayerController? _video;
  late final AnimationController _fade;

  // ── Status ────────────────────────────────────────────────────
  _Phase _phase = _Phase.loading;
  String? _errorMessage;

  // ── Control state (setState-driven) ───────────────────────────
  bool _controlsVisible = true;
  bool _locked = false;
  bool _fullScreen = false;
  double _brightness = 0.5;
  double _volume = 0.5;
  Duration? _scrubPreview;
  _Indicator? _indicator;

  Timer? _controlsTimer;
  Timer? _indicatorTimer;

  bool get _isYoutube => widget.youtubeId != null;
  Color get _accent => _isYoutube ? Colors.red : Theme.of(context).colorScheme.primary;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 250), value: 1);
    _phase = _isYoutube ? _Phase.resolving : _Phase.loading;
    _initBrightnessAndVolume();
    _load();
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _indicatorTimer?.cancel();
    _video?.removeListener(_onVideoTick);
    _video?.dispose();
    _fade.dispose();
    VolumeController.instance.removeListener();
    try {
      ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  // ── Load / source ─────────────────────────────────────────────

  Future<void> _load() async {
    if (_isYoutube) {
      await _resolveAndOpen();
    } else {
      await _open(widget.videoUrl, widget.videoAsset);
    }
  }

  Future<void> _retry() async {
    setState(() {
      _errorMessage = null;
      _phase = _isYoutube ? _Phase.resolving : _Phase.loading;
    });
    await _load();
  }

  Future<void> _resolveAndOpen() async {
    setState(() {
      _phase = _Phase.resolving;
      _errorMessage = null;
    });
    try {
      final url = await SourceResolver.resolveYoutube(widget.youtubeId!);
      if (!mounted) return;
      setState(() => _phase = _Phase.loading);
      await _open(url, null);
    } on SourceResolveException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _open(String? url, String? asset) async {
    final controller = url != null ? VideoPlayerController.networkUrl(Uri.parse(url)) : VideoPlayerController.asset(asset!);
    try {
      await controller.initialize();
    } catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _errorMessage = 'Could not play this video.\n$e';
      });
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }

    controller.addListener(_onVideoTick);
    setState(() {
      _video = controller;
      _phase = _Phase.ready;
    });
    controller.play();
    _startControlsTimer();
  }

  /// Only watches for a playback error; playback values are observed via
  /// [ValueListenableBuilder], so this does NOT setState every tick.
  void _onVideoTick() {
    final value = _video?.value;
    if (value != null && value.hasError && _phase != _Phase.error && mounted) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage = 'Playback failed.\n${value.errorDescription ?? ''}';
      });
    }
  }

  Future<void> _initBrightnessAndVolume() async {
    try {
      _brightness = await ScreenBrightness.instance.application;
      VolumeController.instance.addListener((vol) {
        if (mounted) setState(() => _volume = vol);
      });
      _volume = await VolumeController.instance.getVolume();
      if (mounted) setState(() {});
    } catch (_) {
      // Best-effort; unsupported platforms (web/desktop) silently no-op.
    }
  }

  // ── Controls visibility ───────────────────────────────────────

  void _startControlsTimer() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      if ((_video?.value.isPlaying ?? false) && _scrubPreview == null) {
        setState(() => _controlsVisible = false);
        _fade.reverse();
      }
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) {
      _fade.forward();
      _startControlsTimer();
    } else {
      _fade.reverse();
    }
  }

  void _keepControlsAlive() {
    setState(() => _controlsVisible = true);
    _fade.forward();
    _startControlsTimer();
  }

  // ── Playback actions ──────────────────────────────────────────

  void _playPause() {
    final v = _video;
    if (v == null) return;
    if (v.value.isPlaying) {
      v.pause();
      _controlsTimer?.cancel();
      setState(() => _controlsVisible = true);
      _fade.forward();
    } else {
      v.play();
      _startControlsTimer();
    }
  }

  void _seekBy(Duration delta) {
    final v = _video;
    if (v == null) return;
    var target = v.value.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (target > v.value.duration) target = v.value.duration;
    v.seekTo(target);
    // Don't surface controls — double-tap seek shows only the ripple feedback.
  }

  void _setSpeed(double speed) => _video?.setPlaybackSpeed(speed);

  // ── Scrubbing ─────────────────────────────────────────────────

  void _beginScrub() {
    _controlsTimer?.cancel();
    setState(() {
      _scrubPreview = _video?.value.position ?? Duration.zero;
      _controlsVisible = true;
    });
    _fade.forward();
  }

  void _scrubByDelta(Duration delta) {
    if (_scrubPreview == null) return;
    final dur = _video?.value.duration ?? Duration.zero;
    var target = _scrubPreview! + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (target > dur) target = dur;
    setState(() => _scrubPreview = target);
  }

  void _scrubToFraction(double fraction) {
    final dur = _video?.value.duration ?? Duration.zero;
    final ms = (fraction.clamp(0.0, 1.0) * dur.inMilliseconds).round();
    setState(() => _scrubPreview = Duration(milliseconds: ms));
  }

  void _endScrub() {
    final target = _scrubPreview;
    if (target != null) _video?.seekTo(target);
    setState(() => _scrubPreview = null);
    _startControlsTimer();
  }

  // ── Brightness / volume ───────────────────────────────────────

  Future<void> _setBrightness(double value) async {
    final v = value.clamp(0.0, 1.0);
    setState(() => _brightness = v);
    _showIndicator(_Indicator.brightness);
    try {
      await ScreenBrightness.instance.setApplicationScreenBrightness(v);
    } catch (_) {}
  }

  Future<void> _setVolume(double value) async {
    final v = value.clamp(0.0, 1.0);
    setState(() => _volume = v);
    _showIndicator(_Indicator.volume);
    try {
      await VolumeController.instance.setVolume(v);
    } catch (_) {}
  }

  void _showIndicator(_Indicator kind) {
    setState(() => _indicator = kind);
    _indicatorTimer?.cancel();
    _indicatorTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _indicator = null);
    });
  }

  // ── Lock / fullscreen ─────────────────────────────────────────

  void _toggleLock() {
    setState(() {
      _locked = !_locked;
      _controlsVisible = true;
    });
    if (_locked) {
      _fade.reverse();
    } else {
      _fade.forward();
      _startControlsTimer();
    }
  }

  void _toggleFullScreen() {
    setState(() => _fullScreen = !_fullScreen);
    if (_fullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_fullScreen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_fullScreen) {
          _toggleFullScreen();
        }
      },
      child: Scaffold(
        appBar: !_fullScreen ? AppBar() : null,
        // backgroundColor: Colors.black,
        body: Center(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    switch (_phase) {
      case _Phase.error:
        return _buildError();
      case _Phase.resolving:
        return const _Loading();
      case _Phase.loading:
        return const _Loading();
      case _Phase.ready:
        return _buildPlayer();
    }
  }

  Widget _buildPlayer() {
    final video = _video!;
    return AspectRatio(
      aspectRatio: video.value.aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(video),

          // Buffering spinner — observes the video directly.
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: video,
            builder: (context, value, _) => value.isBuffering ? const Center(child: CircularProgressIndicator(color: Colors.white)) : const SizedBox.shrink(),
          ),

          GestureLayer(
            seekStepSeconds: _seekStep.inSeconds,
            brightness: () => _brightness,
            volume: () => _volume,
            onToggleControls: _toggleControls,
            onSeekBack: () => _seekBy(-_seekStep),
            onSeekForward: () => _seekBy(_seekStep),
            onPlayPause: _playPause,
            onBrightness: _setBrightness,
            onVolume: _setVolume,
            onScrubStart: _beginScrub,
            onScrubUpdate: _scrubByDelta,
            onScrubEnd: _endScrub,
          ),
          if (!_locked)
            FadeTransition(
              opacity: _fade,
              child: IgnorePointer(ignoring: !_controlsVisible, child: _buildControls(video)),
            ),

          if (_locked)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.5)),
                  icon: const Icon(Icons.lock_rounded, color: Colors.white),
                  onPressed: _toggleLock,
                ),
              ),
            ),

          if (_scrubPreview != null) _ScrubPreview(position: _scrubPreview!, duration: video.value.duration),

          if (_indicator == _Indicator.brightness) SideIndicator(icon: Icons.brightness_6_rounded, value: _brightness, alignment: Alignment.centerLeft),
          if (_indicator == _Indicator.volume) SideIndicator(icon: _volume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded, value: _volume, alignment: Alignment.centerRight),
        ],
      ),
    );
  }

  Widget _buildControls(VideoPlayerController video) {
    // While controls are visible, a tap on any empty area hides them. Buttons
    // are descendants so they win the tap; drags fall through to GestureLayer
    // (translucent), keeping brightness/volume/scrub working.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        if (_controlsVisible) _toggleControls();
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent, Colors.transparent, Colors.black.withValues(alpha: 0.85)],
            stops: const [0.0, 0.2, 0.7, 1.0],
          ),
        ),
        child: Column(
          children: [
            if (_fullScreen)
              TopBar(
                title: widget.title ?? 'Now Playing',
                isYoutube: _isYoutube,
                isFullScreen: _fullScreen,
                onBack: () {
                  if (_fullScreen) {
                    _toggleFullScreen();
                  } else {
                    Navigator.maybePop(context);
                  }
                },
              ),

            // Playback-driven rows observe the video's own ValueNotifier.
            Expanded(
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: video,
                builder: (context, value, _) => CenterControls(isPlaying: value.isPlaying, onPlayPause: _playPause),
              ),
            ),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: video,
              builder: (context, value, _) {
                final position = _scrubPreview ?? value.position;
                final duration = value.duration;
                final total = duration.inMilliseconds;
                final progress = total > 0 ? position.inMilliseconds / total : 0.0;
                return BottomBar(
                  position: position,
                  duration: duration,
                  progress: progress.clamp(0.0, 1.0),
                  speed: value.playbackSpeed,
                  accent: _accent,
                  isFullScreen: _fullScreen,
                  onSeekStart: _beginScrub,
                  onSeekTo: _scrubToFraction,
                  onSeekEnd: _endScrub,
                  onSpeed: () => _openSpeedSheet(value.playbackSpeed),
                  onLock: _toggleLock,
                  onFullScreen: _toggleFullScreen,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSpeedSheet(double current) async {
    _controlsTimer?.cancel();
    await PlayerSheets.speed(context, current: current, onSelect: _setSpeed);
    _keepControlsAlive();
  }

  Widget _buildError() {
    return CustomErrorWidget(
      errorMessage: _errorMessage ?? context.tr('somethingWentWrong'),
      onRetry: _retry,
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const CircularProgressIndicator();
  }
}

/// Floating bubble showing the target time while scrubbing.
class _ScrubPreview extends StatelessWidget {
  const _ScrubPreview({required this.position, required this.duration});

  final Duration position;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(12)),
        child: Text(
          '${formatDuration(position)} / ${formatDuration(duration)}',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}
