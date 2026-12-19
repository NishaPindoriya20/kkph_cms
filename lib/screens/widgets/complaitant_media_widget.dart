import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/screens/widgets/attachment_widget.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class ComplaitantMediaWidget extends StatelessWidget {
  const ComplaitantMediaWidget({
    required this.images,
    required this.videoUrl,
    required this.audioUrl,
    super.key,
  });
  final List<ImageModel> images;
  final String videoUrl;
  final String audioUrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.sp(context)),
        Text(
          context.tr('complaintMediaLbl'),
          style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.3),
        ),

        SizedBox(height: 10.sp(context)),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Padding(
            padding: EdgeInsets.all(12.sp(context)),
            child: AttachmentsWidget(images: images, videoUrl: videoUrl, audioUrl: audioUrl),
          ),
        ),
      ],
    );
  }
}
