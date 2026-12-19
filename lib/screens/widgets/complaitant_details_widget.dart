import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/utils/num_extension.dart';

import 'package:material_ui/material_ui.dart';

class ComplaitantDetailsWidget extends StatelessWidget {
  const ComplaitantDetailsWidget({required this.context, required this.complaint, super.key});

  final BuildContext context;
  final ComplaintListModel complaint;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.sp(context)),

        Text(
          context.tr('complainantDetailsLbl'),
          style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.3),
        ),
        SizedBox(height: 10.sp(context)),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              if (complaint.complainantName.isNotEmpty)
                _buildDetailItem(
                  context: context,
                  icon: Icons.person_outline_rounded,
                  label: context.tr('complainantNameLbl'),
                  value: complaint.complainantName,
                ),

              if (complaint.complainantPhone.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
                  child: Divider(height: 1, color: Theme.of(context).colorScheme.outline),
                ),

                _buildDetailItem(
                  context: context,
                  icon: Icons.phone_outlined,
                  label: context.tr('phoneLbl'),
                  value: complaint.complainantPhone,
                ),
              ],
              if (complaint.addedBy.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
                  child: Divider(height: 1, color: Theme.of(context).colorScheme.outline),
                ),

                _buildDetailItem(
                  context: context,
                  icon: Icons.person_outline_rounded,
                  label: context.tr('addedByLbl'),
                  value: complaint.addedBy,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 12.sp(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20.sp(context)),
          SizedBox(width: 8.sp(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 13.sp(context), color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.65), fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 3.sp(context)),
                Text(
                  value.isNotEmpty ? value : '',
                  style: TextStyle(fontSize: 15.sp(context), color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
