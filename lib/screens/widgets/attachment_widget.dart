import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/audio_player_dialog.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:material_ui/material_ui.dart';

class AttachmentsWidget extends StatelessWidget {
  const AttachmentsWidget({
    super.key,
    this.images,
    this.technicianImages,
    this.videoUrl = '',
    this.audioUrl = '',
  });

  final List<ImageModel>? images;
  final List<TechnicianImageModel>? technicianImages;

  final String videoUrl;
  final String audioUrl;

  @override
  Widget build(BuildContext context) {
    final imageUrls = [
      ...(images?.map((e) => e.image) ?? []),
      ...(technicianImages?.map((e) => e.image) ?? []),
    ];

    if (imageUrls.isEmpty && videoUrl.isEmpty && audioUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - (11.sp(context) * 2)) / 3;
            return Wrap(
              spacing: 8.sp(context),
              runSpacing: 8.sp(context),
              children: List.generate(
                imageUrls.length + (videoUrl.isNotEmpty ? 1 : 0) + (audioUrl.isNotEmpty ? 1 : 0),
                (index) {
                  /// Images
                  if (index < imageUrls.length) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Routes.fullScreenImageViewer,
                          arguments: {
                            'images': imageUrls,
                            'initialIndex': index,
                          },
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.sp(context)),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.sp(context)),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11.sp(context)),
                            child: CustomImageWidget(
                              imagePath: imageUrls[index],
                              height: 90.sp(context),
                              width: cardWidth,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  /// Video
                  final videoIndex = imageUrls.length;

                  if (videoUrl.isNotEmpty && index == videoIndex) {
                    return _mediaIconTile(
                      width: cardWidth,
                      context: context,
                      icon: Icons.videocam,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Routes.customVideoPlayer,
                          arguments: {
                            'videoUrl': videoUrl,
                          },
                        );
                      },
                    );
                  }

                  /// Audio
                  final audioIndex = imageUrls.length + (videoUrl.isNotEmpty ? 1 : 0);

                  if (audioUrl.isNotEmpty && index == audioIndex) {
                    return _mediaIconTile(
                      width: cardWidth,
                      context: context,
                      icon: Icons.mic,
                      onTap: () {
                        showDialog(
                          context: context,

                          builder: (_) => AudioPlayerDialog(
                            audioUrl: audioUrl,
                          ),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

Widget _mediaIconTile({
  required BuildContext context,
  required IconData icon,
  required VoidCallback onTap,
  required double width,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: width,
      height: 90.sp(context),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.sp(context)),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        ),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Center(
        child: Icon(
          icon,
          color: Theme.of(context).primaryColor,
          size: 28.sp(context),
        ),
      ),
    ),
  );
}
  // SizedBox(
        //   height: 90.sp(context),
        //   child: ListView.separated(
        //     scrollDirection: Axis.horizontal,
        //     itemCount: imageUrls.length + (videoUrl.isNotEmpty ? 1 : 0) + (audioUrl.isNotEmpty ? 1 : 0),
        //     separatorBuilder: (_, _) => SizedBox(width: 8.sp(context)),
        //     itemBuilder: (context, index) {
        //       /// Images
        //       if (index < imageUrls.length) {
        //         return GestureDetector(
        //           onTap: () {
        //             Navigator.pushNamed(
        //               context,
        //               Routes.fullScreenImageViewer,
        //               arguments: {
        //                 'images': imageUrls,
        //                 'initialIndex': index,
        //               },
        //             );
        //           },
        //           child: ClipRRect(
        //             borderRadius: BorderRadius.circular(12.sp(context)),

        //             child: Container(
        //               decoration: BoxDecoration(
        //                 borderRadius: BorderRadius.circular(12.sp(context)),
        //                 border: Border.all(
        //                   color: Theme.of(context).colorScheme.outline,
        //                 ),
        //               ),
        //               child: ClipRRect(
        //                 borderRadius: BorderRadius.circular(11.sp(context)),
        //                 child: CustomImageWidget(
        //                   imagePath: imageUrls[index],
        //                   height: 90.sp(context),
        //                   width: 110.sp(context),
        //                 ),
        //               ),
        //             ),
        //           ),
        //         );
        //       }

        //       /// Video
        //       final videoIndex = imageUrls.length;

        //       if (videoUrl.isNotEmpty && index == videoIndex) {
        //         return _mediaIconTile(
        //           context: context,
        //           icon: Icons.videocam,
        //           onTap: () {
        //             Navigator.pushNamed(
        //               context,
        //               Routes.customVideoPlayer,
        //               arguments: {
        //                 'videoUrl': videoUrl,
        //               },
        //             );
        //           },
        //         );
        //       }

        //       /// Audio
        //       final audioIndex = imageUrls.length + (videoUrl.isNotEmpty ? 1 : 0);

        //       if (audioUrl.isNotEmpty && index == audioIndex) {
        //         return _mediaIconTile(
        //           context: context,
        //           icon: Icons.mic,
        //           onTap: () {
        //             showDialog(
        //               context: context,
        //               barrierDismissible: false,
        //               builder: (_) => AudioPlayerDialog(
        //                 audioUrl: audioUrl,
        //               ),
        //             );
        //           },
        //         );
        //       }

        //       return const SizedBox();
        //     },
        //   ),
        // ),
