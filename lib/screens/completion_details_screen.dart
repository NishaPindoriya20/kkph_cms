import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/screens/widgets/attachment_widget.dart';

import 'package:complain_management/utils/date_formatter.dart';

import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_marquee_widget.dart';
import 'package:complain_management/widgets/read_more_widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class CompletionDetailsScreen extends StatefulWidget {
  const CompletionDetailsScreen({
    required this.completionNote,
    required this.completionVideoUrl,
    required this.proofImages,
    required this.date,
    required this.location,
    required this.problemDescription,
    super.key,
  });

  final String completionNote;
  final String completionVideoUrl;
  final List<TechnicianImageModel> proofImages;
  final String date;
  final String location;
  final String problemDescription;

  static Route<dynamic> route(RouteSettings settings) {
    final args = settings.arguments! as Map<String, dynamic>;

    return CupertinoPageRoute(
      builder: (_) => CompletionDetailsScreen(
        completionNote: args['completionNote'] as String,
        completionVideoUrl: args['completionVideoUrl'] as String,
        proofImages: args['proofImages'] as List<TechnicianImageModel>,
        date: args['date'] as String,
        location: args['location'] as String,
        problemDescription: args['problemDescription'] as String,
      ),
    );
  }

  @override
  State<CompletionDetailsScreen> createState() => _CompletionDetailsScreenState();
}

class _CompletionDetailsScreenState extends State<CompletionDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLow, // Soft page background
      appBar: AppBar(
        title: Text(context.tr('submittedDetailsLbl')),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.sp(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: COMPLAINT METADATA & OVERVIEW ---
            Text(
              context.tr('complainantDetailsLbl'),
              style: TextStyle(
                fontSize: 14.sp(context),
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 8.sp(context)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.sp(context)),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20.sp(context)),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: .10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: theme.colorScheme.primary,
                        size: 20.sp(context),
                      ),
                      SizedBox(width: 8.sp(context)),
                      Expanded(
                        child: SizedBox(
                          height: 22.sp(context),
                          child: marqueeText(
                            text: widget.location,
                            textStyle: TextStyle(
                              fontSize: 16.sp(context),
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                            width: context.width,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.sp(context)),
                  Padding(
                    padding: EdgeInsets.only(left: 28.sp(context)),

                    child: Text(
                      AppDateFormatter.format(widget.date),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 13.sp(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.sp(context)),
                    child: Divider(
                      height: 1.sp(context),
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                  _buildTitleDescriptionWidget(
                    context: context,
                    theme: theme,
                    title: 'problemDescriptionLbl',
                    description: widget.problemDescription,
                    titleIcon: Icons.description_rounded,
                  ),
                ],
              ),
            ),

            SizedBox(height: 16.sp(context)),

            // --- SECTION 2: RESOLUTION DETAILS ---
            Text(
              context.tr('completionDetailsLbl'),
              style: TextStyle(
                fontSize: 14.sp(context),
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 8.sp(context)),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.sp(context)),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20.sp(context)),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: .10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.completionNote.isNotEmpty) ...[
                    _buildTitleDescriptionWidget(
                      context: context,
                      theme: theme,
                      title: 'completionNoteLbl',
                      description: widget.completionNote,
                      titleIcon: Icons.rate_review_rounded,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.sp(context)),
                      child: Divider(
                        height: 1.sp(context),
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                      ),
                    ),
                  ],

                  // Proof Section
                  Row(
                    children: [
                      Icon(
                        Icons.collections_rounded,
                        color: theme.colorScheme.primary,
                        size: 18.sp(context),
                      ),
                      SizedBox(width: 8.sp(context)),
                      Text(
                        context.tr('completionProofLbl'),
                        style: TextStyle(
                          fontSize: 14.sp(context),
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.sp(context)),
                  AttachmentsWidget(
                    technicianImages: widget.proofImages,
                    videoUrl: widget.completionVideoUrl,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleDescriptionWidget({
    required BuildContext context,
    required String title,
    required String description,
    required ThemeData theme,
    required IconData titleIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              titleIcon,
              color: theme.colorScheme.primary,
              size: 18.sp(context),
            ),
            SizedBox(width: 8.sp(context)),
            Text(
              context.tr(title),
              style: TextStyle(
                fontSize: 14.sp(context),
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.sp(context)),
        Padding(
          padding: EdgeInsets.only(left: 26.sp(context)),
          child: ReadMoreWidget(
            text: description,
            trimLine: 4,
            fontsize: 14.sp(context),
            fontColor: theme.colorScheme.onSurface.withValues(alpha: 0.85),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
