import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class DetailsSectionWidget extends StatelessWidget {
  const DetailsSectionWidget({
    required this.context,
    required this.department,
    required this.description,
    super.key,
    this.ward,
    this.room,
    this.bed,
    this.holdReason,
    this.completionNote,
    this.showHoldReason = false,
    this.showCompletionNote = false,
  });
  final BuildContext context;
  final String department;
  final String? ward;
  final String? room;
  final String? bed;
  final String description;
  final String? holdReason;
  final String? completionNote;
  final bool showHoldReason;
  final bool showCompletionNote;

  @override
  Widget build(BuildContext context) {
    final location = [
      if (ward != null && ward!.trim().isNotEmpty) ward!.trim(),
      if (room != null && room!.trim().isNotEmpty) '${context.tr('roomLbl')}: ${room!.trim()}',
      if (bed != null && bed!.trim().isNotEmpty) '${context.tr('bedLbl')}: ${bed!.trim()}',
    ].join(' / ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('detailsLbl'),
          style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.3),
        ),
        SizedBox(height: 10.sp(context)),

        _buildCardWrapper(
          context,
          child: Column(
            children: [
              _buildDetailItem(context: context, icon: Icons.apartment_rounded, label: context.tr('departmentLbl'), value: department),

              if (location.isNotEmpty) ...[
                _buildDivider(context),

                _buildLocationRow(context: context, location: location),
              ],

              _buildDivider(context),

              _buildDetailItem(context: context, icon: Icons.note_alt_outlined, label: context.tr('problemDescriptionLbl'), value: description),

              if (showHoldReason && holdReason != null && holdReason!.trim().isNotEmpty) ...[
                _buildDivider(context),

                _buildDetailItem(context: context, icon: Icons.pause_circle_outline_rounded, label: context.tr('holdReasonLbl'), value: holdReason!),
              ],

              if (showCompletionNote && completionNote != null && completionNote!.trim().isNotEmpty) ...[
                _buildDivider(context),

                _buildDetailItem(context: context, icon: Icons.task_alt_outlined, label: context.tr('completionNoteLbl'), value: completionNote!),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardWrapper(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Padding(padding: EdgeInsets.all(16.sp(context)), child: child),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 24.sp(context),
      color: Theme.of(context).colorScheme.outline,
    );
  }

  Widget _buildDetailItem({required BuildContext context, required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21.sp(context), color: Theme.of(context).colorScheme.primary),
        SizedBox(width: 12.sp(context)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.65)),
              ),
              SizedBox(height: 3.sp(context)),
              Text(
                value.isNotEmpty ? value : '-',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationRow({required BuildContext context, required String location}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.location_on_outlined, size: 21.sp(context), color: Theme.of(context).colorScheme.primary),
        SizedBox(width: 12.sp(context)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('locationLbl'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.65),
                ),
              ),
              SizedBox(height: 3.sp(context)),
              Text(
                location,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
