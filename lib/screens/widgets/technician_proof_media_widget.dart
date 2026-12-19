import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/screens/widgets/attachment_widget.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class TechnicianProofMediaWidget extends StatelessWidget {
  const TechnicianProofMediaWidget({
    required this.images,
    required this.videoUrl,
    super.key,
  });
  final List<TechnicianImageModel> images;
  final String videoUrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.sp(context)),

        Text(
          context.tr('technicianProofLbl'),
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
            child: AttachmentsWidget(technicianImages: images, videoUrl: videoUrl),
          ),
        ),
      ],
    );
  }
}
