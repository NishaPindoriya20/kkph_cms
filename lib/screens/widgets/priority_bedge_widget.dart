import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class PriorityBedgeWidget extends StatelessWidget {
  const PriorityBedgeWidget({required this.priorityLabel, required this.priorityColor, super.key});
  final String priorityLabel;
  final Color priorityColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp(context), vertical: 2.sp(context)),
      decoration: BoxDecoration(
        border: Border.all(color: priorityColor),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, size: 10.sp(context), color: priorityColor),
          SizedBox(width: 4.sp(context)),
          Text(
            context.tr(priorityLabel),
            style: TextStyle(color: priorityColor, fontSize: 12.sp(context), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
