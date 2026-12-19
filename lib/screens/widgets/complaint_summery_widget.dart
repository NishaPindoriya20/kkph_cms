// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/screens/widgets/priority_bedge_widget.dart';
// import 'package:complain_management/screens/widgets/task_status_bedge_widget.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:flutter/material.dart';

// class ComplaintSummaryWidget extends StatelessWidget {
//   const ComplaintSummaryWidget({
//     required this.referenceNumber,
//     required this.createdAt,
//     required this.priority,
//     required this.status,
//     this.statusColor,
//     this.priorityColor,

//     super.key,

//     this.assignedTo = '',
//     this.showAssignedTo = false,
//   });
//   final String referenceNumber;
//   final String createdAt;
//   final String priority;
//   final String status;
//   final Color? statusColor;
//   final Color? priorityColor;

//   final String assignedTo;
//   final bool showAssignedTo;

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: colorScheme.surface,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: colorScheme.outline),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(16.sp(context)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         referenceNumber,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(fontSize: 20.sp(context), fontWeight: FontWeight.w800, color: colorScheme.onSurface),
//                       ),
//                       SizedBox(height: 6.sp(context)),
//                       Row(
//                         children: [
//                           Icon(Icons.calendar_today_outlined, size: 14.sp(context), color: colorScheme.onSurfaceVariant),
//                           SizedBox(width: 6.sp(context)),
//                           Text(
//                             createdAt,

//                             style: TextStyle(fontSize: 13.sp(context), color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),

//                 SizedBox(width: 10.sp(context)),

//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     TaskStatusBedgeWidget(statusLabel: status, statusColor: statusColor!),
//                     SizedBox(height: 6.sp(context)),
//                     PriorityBedgeWidget(priorityLabel: priority, priorityColor: priorityColor!),
//                   ],
//                 ),
//               ],
//             ),
//             if (showAssignedTo && assignedTo.isNotEmpty) ...[
//               SizedBox(height: 10.sp(context)),
//               Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: 10.sp(context),
//                   vertical: 8.sp(context),
//                 ),
//                 decoration: BoxDecoration(
//                   color: colorScheme.primaryContainer.withValues(alpha: 0.35),
//                   borderRadius: BorderRadius.circular(10.sp(context)),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(5.sp(context)),
//                       decoration: BoxDecoration(
//                         color: colorScheme.primary.withValues(alpha: 0.12),
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: Icon(Icons.person_outline_rounded, size: 16.sp(context), color: colorScheme.primary),
//                     ),
//                     SizedBox(width: 8.sp(context)),
//                     Text(
//                       '${context.tr('assignedToLbl')}:',
//                       style: TextStyle(fontSize: 11.sp(context), fontWeight: FontWeight.w500, color: colorScheme.onSurfaceVariant),
//                     ),
//                     SizedBox(width: 5.sp(context)),
//                     Expanded(
//                       child: Text(
//                         assignedTo,

//                         style: TextStyle(fontSize: 12.sp(context), fontWeight: FontWeight.w600, color: colorScheme.onSurface),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/screens/widgets/priority_bedge_widget.dart';
import 'package:complain_management/screens/widgets/task_status_bedge_widget.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class ComplaintSummaryWidget extends StatelessWidget {
  const ComplaintSummaryWidget({
    required this.referenceNumber,
    required this.createdAt,
    required this.priority,
    required this.status,
    this.statusColor,
    this.priorityColor,
    super.key,
    this.assignedTo = '',
    this.showAssignedTo = false,
  });

  final String referenceNumber;
  final String createdAt;
  final String priority;
  final String status;
  final Color? statusColor;
  final Color? priorityColor;

  final String assignedTo;
  final bool showAssignedTo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reference
            Text(
              referenceNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20.sp(context),
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),

            SizedBox(height: 6.sp(context)),

            // Created date
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14.sp(context),
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 6.sp(context)),
                Text(
                  createdAt,
                  style: TextStyle(
                    fontSize: 13.sp(context),
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            SizedBox(height: 14.sp(context)),

            // Status + Priority
            Wrap(
              spacing: 8.sp(context),
              runSpacing: 6.sp(context),
              children: [
                TaskStatusBedgeWidget(
                  statusLabel: status,
                  statusColor: statusColor ?? colorScheme.primary,
                ),
                PriorityBedgeWidget(
                  priorityLabel: priority,
                  priorityColor: priorityColor ?? colorScheme.error,
                ),
              ],
            ),

            // Assigned To
            if (showAssignedTo && assignedTo.isNotEmpty) ...[
              SizedBox(height: 14.sp(context)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sp(context),
                  vertical: 8.sp(context),
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(
                    alpha: 0.35,
                  ),
                  borderRadius: BorderRadius.circular(10.sp(context)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5.sp(context)),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 16.sp(context),
                        color: colorScheme.primary,
                      ),
                    ),
                    SizedBox(width: 8.sp(context)),
                    Text(
                      '${context.tr('assignedToLbl')}:',
                      style: TextStyle(
                        fontSize: 11.sp(context),
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 5.sp(context)),
                    Expanded(
                      child: Text(
                        assignedTo,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp(context),
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
