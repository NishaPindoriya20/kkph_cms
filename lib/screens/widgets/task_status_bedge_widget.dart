import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class TaskStatusBedgeWidget extends StatelessWidget {
  const TaskStatusBedgeWidget({required this.statusLabel, required this.statusColor, super.key});

  final String statusLabel;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp(context), vertical: 2.sp(context)),
      decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(6)),
      child: Text(
        context.tr(statusLabel),
        style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 12.sp(context), fontWeight: FontWeight.w500),
      ),
    );
  }
}
