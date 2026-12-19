import 'dart:async';
import 'dart:io';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/screens/widgets/dashed_border_painter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class RecordAudioWidget extends StatefulWidget {
  const RecordAudioWidget({
    super.key,
    this.onAudioRecorded,
  });

  final void Function(File? file)? onAudioRecorded;

  @override
  State<RecordAudioWidget> createState() => _RecordAudioWidgetState();
}

class _RecordAudioWidgetState extends State<RecordAudioWidget> {
  late final AudioRecorder _audioRecorder;
  late final AudioPlayer _audioPlayer;

  final ValueNotifier<bool> _isRecordingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> _recordingPathNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<int> _recordDurationNotifier = ValueNotifier<int>(0);

  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _isRecordingNotifier.dispose();
    _recordingPathNotifier.dispose();
    _recordDurationNotifier.dispose();
    super.dispose();
  }

  void _startTimer() {
    _recordDurationNotifier.value = 0;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      _recordDurationNotifier.value++;
    });
  }

  void _stopTimer() {
    _recordingTimer?.cancel();
    _recordDurationNotifier.value = 0;
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/complaint_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        const recordConfig = RecordConfig(numChannels: 1);
        await _audioRecorder.start(recordConfig, path: filePath);

        _startTimer();
        _isRecordingNotifier.value = true;
        _recordingPathNotifier.value = null;
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      _stopTimer();

      if (path != null) {
        await _audioPlayer.setFilePath(path);
        widget.onAudioRecorded?.call(File(path));
      }

      _isRecordingNotifier.value = false;
      _recordingPathNotifier.value = path;
    } catch (e) {
      debugPrint('Error stopping record: $e');
    }
  }

  Future<void> _deleteRecording() async {
    await _audioPlayer.stop();
    widget.onAudioRecorded?.call(null);
    _recordingPathNotifier.value = null;
  }

  String _formatTime(Duration duration) {
    return "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isRecordingNotifier,
      builder: (context, isRecording, child) {
        //  RECORDING STATE
        if (isRecording) {
          return _buildRecordingStateAudiocontainer(context);
        }
        //  INITIAL STATE (Tap to record)
        return _buildInitialStateRecordWidget();
      },
    );
  }

  Widget _buildInitialStateRecordWidget() {
    return ValueListenableBuilder<String?>(
      valueListenable: _recordingPathNotifier,
      builder: (context, recordingPath, child) {
        if (recordingPath == null) {
          return GestureDetector(
            onTap: _startRecording,

            child: Padding(
              padding: EdgeInsets.all(2.sp(context)),
              child: CustomPaint(
                painter: DashedBorderPainter(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.sp(context)),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.sp(context)),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.mic_none_outlined, color: Theme.of(context).colorScheme.primary, size: 24.sp(context)),
                      ),
                      SizedBox(height: 6.sp(context)),
                      Text(
                        context.tr('tapToRecordAudioLbl'),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // (Audio Player with Delete)
        return _buildPlayWithDeleteContainer();
      },
    );
  }

  Widget _buildRecordingStateAudiocontainer(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sp(context)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8.sp(context)),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.mic, color: Theme.of(context).colorScheme.primary, size: 24.sp(context)),
          SizedBox(width: 12.sp(context)),
          ValueListenableBuilder<int>(
            valueListenable: _recordDurationNotifier,
            builder: (context, duration, child) {
              return Text(
                '${context.tr('recordingLbl')}... ${_formatTime(Duration(seconds: duration))}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp(context),
                ),
              );
            },
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.stop_circle, color: Theme.of(context).colorScheme.primary, size: 30.sp(context)),
            onPressed: _stopRecording,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayWithDeleteContainer() {
    return StreamBuilder<PlayerState>(
      stream: _audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playing = snapshot.data?.playing ?? false;

        return Container(
          padding: EdgeInsets.all(12.sp(context)),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12.sp(context)),
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          child: StreamBuilder<Duration>(
            stream: _audioPlayer.positionStream,
            builder: (context, positionSnapshot) {
              final position = positionSnapshot.data ?? Duration.zero;

              return StreamBuilder<Duration?>(
                stream: _audioPlayer.durationStream,
                builder: (context, durationSnapshot) {
                  final duration = durationSnapshot.data ?? Duration.zero;

                  return Row(
                    children: [
                      Container(
                        width: 45.sp(context),
                        height: 45.sp(context),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(12.sp(context)),
                        ),
                        child: IconButton(
                          iconSize: 30.sp(context),
                          icon: Icon(
                            playing ? Icons.pause : Icons.play_arrow,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                          onPressed: () async {
                            if (playing) {
                              await _audioPlayer.pause();
                            } else {
                              if (_audioPlayer.position >= duration) {
                                await _audioPlayer.seek(Duration.zero);
                              }
                              await _audioPlayer.play();
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Slider(
                              value: position.inMilliseconds.toDouble().clamp(
                                0,
                                duration.inMilliseconds.toDouble(),
                              ),
                              max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1,
                              onChanged: (value) {
                                _audioPlayer.seek(
                                  Duration(milliseconds: value.toInt()),
                                );
                              },
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
                              child: Row(
                                children: [
                                  Text(
                                    _formatTime(position),
                                    style: TextStyle(fontSize: 12.sp(context)),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _formatTime(duration),
                                    style: TextStyle(fontSize: 12.sp(context)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _deleteRecording,
                        child: Container(
                          padding: EdgeInsets.all(4.sp(context)),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(Icons.close, color: Colors.red, size: 14.sp(context)),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
