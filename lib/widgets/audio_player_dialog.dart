import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerDialog extends StatefulWidget {
  const AudioPlayerDialog({
    required this.audioUrl,
    super.key,
  });
  final String audioUrl;

  @override
  State<AudioPlayerDialog> createState() => _AudioPlayerDialogState();
}

class _AudioPlayerDialogState extends State<AudioPlayerDialog> {
  final AudioPlayer _player = AudioPlayer();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _player.setUrl(widget.audioUrl);
    } catch (e) {
      debugPrint('Audio Error: $e');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('audioPlayerLbl')),
      content: isLoading
          ? SizedBox(
              height: 150.sp(context),
              child: const Center(child: CircularProgressIndicator()),
            )
          : StreamBuilder<PlayerState>(
              stream: _player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamBuilder<Duration>(
                      stream: _player.positionStream,
                      builder: (context, positionSnapshot) {
                        final position = positionSnapshot.data ?? Duration.zero;

                        return StreamBuilder<Duration?>(
                          stream: _player.durationStream,
                          builder: (context, durationSnapshot) {
                            final duration = durationSnapshot.data ?? Duration.zero;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 60.sp(context),
                                  height: 60.sp(context),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(12.sp(context)),
                                  ),
                                  child: IconButton(
                                    iconSize: 40.sp(context),
                                    icon: Icon(
                                      playing ? Icons.pause : Icons.play_arrow,
                                      color: Theme.of(context).colorScheme.onPrimary,
                                    ),
                                    onPressed: () async {
                                      if (playing) {
                                        await _player.pause();
                                      } else {
                                        await _player.play();
                                      }
                                    },
                                  ),
                                ),

                                Expanded(
                                  child: SizedBox(
                                    height: 70.sp(context),
                                    child: Column(
                                      children: [
                                        Slider(
                                          value: position.inMilliseconds.toDouble().clamp(
                                            0,
                                            duration.inMilliseconds.toDouble(),
                                          ),
                                          max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1,
                                          onChanged: (value) {
                                            _player.seek(
                                              Duration(
                                                milliseconds: value.toInt(),
                                              ),
                                            );
                                          },
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
                                          child: Row(
                                            children: [
                                              Text(
                                                "${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')} ",
                                                style: TextStyle(fontSize: 12.sp(context)),
                                              ),
                                              const Spacer(),
                                              Text(
                                                "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}",
                                                style: TextStyle(fontSize: 12.sp(context)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                );
              },
            ),
    );
  }
}
