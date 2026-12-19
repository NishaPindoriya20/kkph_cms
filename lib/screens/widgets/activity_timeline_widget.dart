import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/utils/date_formatter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class ActivityTimelineWidget extends StatelessWidget {
  const ActivityTimelineWidget({required this.activityTimeline, super.key});

  final List<ActivityTimelineModel> activityTimeline;

  @override
  Widget build(BuildContext context) {
    if (activityTimeline.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sp(context)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        children: List.generate(
          activityTimeline.length,
          (index) {
            final activity = activityTimeline[index];

            return _buildTimelineItem(
              context: context,
              activity: activity,
              isLast: index == activityTimeline.length - 1,
            );
          },
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required BuildContext context,
    required ActivityTimelineModel activity,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimelineIndicator(context, isLast: isLast),

          SizedBox(width: 14.sp(context)),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20.sp(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        activity.event,
                        style: TextStyle(fontSize: 14.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      Text(
                        AppDateFormatter.format(activity.createdAt),
                        style: TextStyle(fontSize: 11.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),

                  SizedBox(height: 5.sp(context)),

                  /// Actor
                  _buildActor(context, activity.actorName),

                  /// Note
                  if (activity.note.isNotEmpty) ...[
                    SizedBox(height: 5.sp(context)),
                    Text(
                      activity.note,
                      style: TextStyle(fontSize: 13.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                    ),
                  ],

                  /// Metadata
                  if (activity.metadata != null) _buildMetadata(context, activity),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineIndicator(BuildContext context, {required bool isLast}) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(top: 3.sp(context)),
      child: SizedBox(
        width: 20.sp(context),
        child: Column(
          children: [
            Container(
              width: 14.sp(context),
              height: 14.sp(context),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor,
                border: Border.all(color: Theme.of(context).colorScheme.surface, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.25),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  margin: EdgeInsets.symmetric(vertical: 3.sp(context)),
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActor(BuildContext context, String actorName) {
    return Row(
      children: [
        Icon(Icons.person_outline_rounded, size: 14.sp(context), color: Theme.of(context).colorScheme.onSurfaceVariant),
        SizedBox(width: 4.sp(context)),
        Expanded(
          child: Text(
            actorName,
            style: TextStyle(fontSize: 12.sp(context), fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadata(BuildContext context, ActivityTimelineModel activity) {
    final metadata = activity.metadata;

    if (metadata == null) {
      return const SizedBox.shrink();
    }

    final hasTechnicianName = metadata.technicianName?.isNotEmpty == true;

    final hasFromTo = metadata.from?.isNotEmpty == true && metadata.to?.isNotEmpty == true;

    if (!hasTechnicianName && !hasFromTo) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.sp(context)),
      padding: EdgeInsets.all(10.sp(context)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10.sp(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Technician Assigned
          if (hasTechnicianName)
            _buildMetadataRow(
              context,
              icon: Icons.engineering_outlined,
              label: context.tr('technicianLbl'),
              value: metadata.technicianName!,
            ),

          // Reassigned / Priority changed
          if (hasFromTo)
            Padding(
              padding: EdgeInsets.only(top: hasTechnicianName ? 6.sp(context) : 0),
              child: _buildMetadataRow(
                context,
                icon: Icons.swap_horiz_rounded,
                label: context.tr('changedLbl'),
                value: '${metadata.from} → ${metadata.to}',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.sp(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15.sp(context), color: Theme.of(context).colorScheme.primary),

          SizedBox(width: 7.sp(context)),

          Text(
            '$label: ',
            style: TextStyle(fontSize: 12.sp(context), fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
          ),

          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12.sp(context), fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
