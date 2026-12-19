import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/screens/widgets/priority_bedge_widget.dart';
import 'package:complain_management/screens/widgets/task_status_bedge_widget.dart';
import 'package:complain_management/utils/date_formatter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_marquee_widget.dart';
import 'package:complain_management/widgets/read_more_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({required this.complaint, required this.showStatusChip, this.isdeptComplaints = false, this.showAssignee = false, super.key});

  final bool showStatusChip;
  final ComplaintListModel complaint;
  final bool? showAssignee;
  final bool? isdeptComplaints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final location = [
      if (complaint.wardName.trim().isNotEmpty) complaint.wardName.trim(),
      if (complaint.roomName.trim().isNotEmpty) '${context.tr('roomLbl')}: ${complaint.roomName.trim()}',
      if (complaint.bedName.trim().isNotEmpty) '${context.tr('bedLbl')}: ${complaint.bedName.trim()}',
    ].join(' / ');
    return GestureDetector(
      onTap: () {
        if (isdeptComplaints ?? false) {
          Navigator.pushNamed(context, Routes.deptComplaintsDetailsScreen, arguments: {'complaint': complaint, 'complaintId': complaint.id});
        } else {
          Navigator.pushNamed(context, Routes.taskDetailsScreen, arguments: {'complaint': complaint});
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.sp(context)),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16.sp(context)),
          border: Border.all(color: colorScheme.outline),
        ),
        child: Padding(
          padding: EdgeInsets.all(14.sp(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTaskHeader(
                context: context,
                location: location,
                date: complaint.createdAt,
                priority: complaint.priority,
                currentStatus: complaint.status,
                showStatusChip: showStatusChip,
                referenceId: complaint.referenceNumber,
              ),

              if (showAssignee! && complaint.assignedTo.isNotEmpty) ...[
                SizedBox(height: 10.sp(context)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.sp(context), vertical: 8.sp(context)),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10.sp(context)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(5.sp(context)),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(Icons.person_outline_rounded, size: 16.sp(context), color: colorScheme.primary),
                      ),
                      SizedBox(width: 8.sp(context)),
                      Text(
                        '${context.tr('assignedToLbl')}:',
                        style: TextStyle(fontSize: 11.sp(context), fontWeight: FontWeight.w500, color: colorScheme.onSurfaceVariant),
                      ),
                      SizedBox(width: 5.sp(context)),
                      Expanded(
                        child: Text(
                          complaint.assignedTo,

                          style: TextStyle(fontSize: 12.sp(context), fontWeight: FontWeight.w600, color: colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (complaint.description.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.sp(context)),
                  child: Divider(height: 1, thickness: 1, color: colorScheme.outline),
                ),

                ReadMoreWidget(
                  text: complaint.description,
                  fontsize: 14.sp(context),
                  fontColor: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskHeader({
    required BuildContext context,
    required String location,
    required String date,
    required PriorityType priority,
    required StatusType currentStatus,
    required bool showStatusChip,
    required String referenceId,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          padding: EdgeInsets.all(4.sp(context)),
          child: Icon(Icons.apartment_rounded, color: colorScheme.primary.withValues(alpha: 0.5), size: 32.sp(context)),
        ),

        SizedBox(width: 8.sp(context)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                referenceId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp(context),
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
              SizedBox(height: 2.sp(context)),
              SizedBox(
                height: 22.sp(context),
                child: marqueeText(
                  text: location,
                  textStyle: TextStyle(fontSize: 13.sp(context), fontWeight: FontWeight.w500, color: colorScheme.onSurfaceVariant),
                  width: context.width,
                ),
              ),

              SizedBox(height: 2.sp(context)),

              Row(
                children: [
                  if (context.read<UserDetailsCubit>().isSuperAdmin()) ...[
                    Text(
                      '${complaint.departmentName} / ',
                      style: TextStyle(fontSize: 13.sp(context), fontWeight: FontWeight.w400, color: colorScheme.onSurfaceVariant),
                    ),
                    SizedBox(width: 4.sp(context)),
                  ],
                  Text(
                    AppDateFormatter.format(date),
                    style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13.sp(context), fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(width: 8.sp(context)),

        // Priority + Status
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PriorityBedgeWidget(priorityLabel: complaint.priority.label, priorityColor: complaint.priority.color),

            // Status ONLY in All tab
            if (showStatusChip) ...[
              SizedBox(height: 5.sp(context)),
              TaskStatusBedgeWidget(statusLabel: complaint.status.label, statusColor: complaint.status.color),
            ],
          ],
        ),
      ],
    );
  }
}
// import 'package:complain_management/cubit/hold_task_cubit.dart';
// import 'package:complain_management/cubit/start_task_cubit.dart';
// import 'package:complain_management/cubit/user_details_cubit.dart';
// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/screens/task_screen.dart';
// import 'package:complain_management/screens/home_page.dart';
// import 'package:complain_management/screens/widgets/attachment_widget.dart';
// import 'package:complain_management/screens/widgets/complete_task_bottomsheet.dart';
// import 'package:complain_management/theme/colors.dart';
// import 'package:complain_management/utils/date_formatter.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/utils/uiutils.dart';
// import 'package:complain_management/widgets/confirmation_dialog_widget.dart';
// import 'package:complain_management/widgets/custom_button_widget.dart';
// import 'package:complain_management/widgets/custom_marquee_widget.dart';
// import 'package:complain_management/widgets/custom_textfield.dart';
// import 'package:complain_management/widgets/read_more_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// class TaskCard extends StatefulWidget {
//   const TaskCard({
//     required this.complaintId,
//     required this.holdReason,
//     required this.date,
//     required this.title,
//     required this.images,
//     required this.videoUrl,
//     required this.audioUrl,
//     required this.location,
//     required this.priority,
//     required this.currentStatus,
//     required this.onViewDetails,
//     required this.assignedTo,
//     required this.onViewSubmittedDetails,

//     super.key,
//   });

//   final String title;
//   final String date;
//   final String location;
//   final String priority;
//   final String holdReason;
//   final String assignedTo;
//   final StatusType currentStatus;
//   final int complaintId;
//   final List<ImageModel> images;
//   final String videoUrl;
//   final String audioUrl;

//   final VoidCallback onViewDetails;
//   final VoidCallback onViewSubmittedDetails;

//   @override
//   State<TaskCard> createState() => _TaskCardState();
// }

// class _TaskCardState extends State<TaskCard> {
//   final reasonController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();

//   void _showHoldReasonDialog({required BuildContext context}) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           //backgroundColor: Theme.of(context).colorScheme.surface,
//           content: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   context.tr('pleaseEnterReasonToPutThisTaskOnHoldLbl'),
//                   style: TextStyle(
//                     fontSize: 16.sp(context),
//                     fontWeight: FontWeight.bold,
//                     color: Theme.of(context).colorScheme.onSurface,
//                   ),
//                 ),
//                 SizedBox(height: 10.sp(context)),
//                 CustomTextField(
//                   controller: reasonController,
//                   maxLines: 2,
//                   textColor: Theme.of(context).colorScheme.onSurface,
//                   hintText: context.trRead('enterHoldReasonLbl'),
//                   borderColor: Theme.of(context).colorScheme.surfaceDim,
//                   borderType: CustomTextFormFieldBorder.outline,
//                   fillColor: Theme.of(context).colorScheme.surface,
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return context.trRead('pleaseEnterReasonLbl');
//                     }
//                     return null;
//                   },
//                 ),
//                 SizedBox(height: 10.sp(context)),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CustomButtonWidget(
//                         height: 40,
//                         borderRadius: 12,
//                         width: context.width,
//                         onTap: () => Navigator.pop(dialogContext),
//                         text: context.tr('cancelLbl'),
//                         fontSize: 15,
//                       ),
//                     ),
//                     SizedBox(width: 10.sp(context)),
//                     Expanded(
//                       child: BlocProvider(
//                         create: (context) => HoldTaskCubit(),
//                         child: BlocConsumer<HoldTaskCubit, HoldTaskState>(
//                           listener: (context, state) {
//                             if (state is HoldTaskSuccess) {
//                               Navigator.pop(context);
//                               if (taskGlobalKey.currentState != null) {
//                                 taskGlobalKey.currentState?.updateTaskStatusLocally(
//                                   complaintId: widget.complaintId,
//                                   newStatus: StatusType.onHold,
//                                   holdReason: state.holdReason,
//                                 );
//                               }
//                               if (homeGlobalKey.currentState != null) {
//                                 homeGlobalKey.currentState?.updateAnalyticsLocally(
//                                   oldStatus: StatusType.inProgress,
//                                   newStatus: StatusType.onHold,
//                                 );
//                               }
//                               reasonController.clear();
//                               UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.green, errorMessage: context.trRead('taskPutOnHoldSuccessfullyAndMovedToOnHoldLbl'));
//                             }
//                             if (state is HoldTaskFailure) {
//                               UiUtils.showCustomSnackBar(
//                                 context: context,
//                                 backgroundColor: Colors.red,
//                                 errorMessage: state.errorMessage,
//                               );
//                             }
//                           },
//                           builder: (context, state) {
//                             return CustomButtonWidget(
//                               height: 40,
//                               borderRadius: 12,
//                               isLoading: state is HoldTaskProgress,
//                               width: context.width,
//                               onTap: () {
//                                 if (!(_formKey.currentState?.validate() ?? false)) return;
//                                 context.read<HoldTaskCubit>().holdTask(
//                                   complaintId: widget.complaintId,
//                                   holdReason: reasonController.text,
//                                 );
//                               },
//                               text: context.tr('submitLbl'),
//                               fontSize: 15,
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Color _getPriorityColor(String priorityLevel) {
//     switch (priorityLevel.toLowerCase()) {
//       case 'criticallbl':
//         return const Color(0xFFE94D4D);
//       case 'highlbl':
//         return const Color(0xFFFF9500);
//       case 'normallbl':
//         return const Color(0xFF008744);
//       case 'lowlbl':
//         return const Color(0xFF3478F6);
//       default:
//         return const Color(0xFF7A869A);
//     }
//   }

//   @override
//   void dispose() {
//     reasonController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final priorityColor = _getPriorityColor(widget.priority);

//     final borderLineColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);
//     final textMain = theme.colorScheme.onSurface;
//     final textSub = theme.colorScheme.onSurface.withValues(alpha: 0.6);
//     final hasAttachments = widget.images.isNotEmpty || widget.videoUrl.isNotEmpty || widget.audioUrl.isNotEmpty;

//     return Container(
//       margin: EdgeInsets.only(bottom: 16.sp(context)),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: BorderRadius.circular(16.sp(context)),
//         border: Border.all(color: borderLineColor),
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(16.sp(context)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             //  Header Segment
//             _buildWardRoomAndPriorityWidget(theme, context, textMain, priorityColor),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(bottom: 14.sp(context)),
//               child: Container(
//                 height: 1,
//                 color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
//               ),
//             ),

//             ///  Problem Description
//             _buildProblemDiscriptionWidget(context, textSub, textMain),
//             // Hold Reason
//             if (widget.currentStatus == StatusType.onHold) ...[
//               _buildHoldReasonWidget(context, textSub, textMain),
//             ],
//             if (context.read<UserDetailsCubit>().isSuperAdmin() && widget.assignedTo.isNotEmpty) ...[
//               _buildAssignedToWidget(context, textSub, textMain),
//             ],

//             ///  Attachments
//             if (hasAttachments)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
//                 child: ListTileTheme(
//                   child: ExpansionTile(
//                     tilePadding: EdgeInsets.zero,
//                     childrenPadding: EdgeInsets.zero,
//                     minTileHeight: 0,
//                     shape: const Border(),
//                     collapsedShape: const Border(),
//                     title: Text(
//                       context.tr('attachmentsLbl'),
//                       style: TextStyle(fontSize: 11.sp(context), color: textSub, fontWeight: FontWeight.w600),
//                     ),
//                     children: [
//                       AttachmentsWidget(
//                         images: widget.images,
//                         videoUrl: widget.videoUrl,
//                         audioUrl: widget.audioUrl,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//             //  Action buttons
//             if (context.read<UserDetailsCubit>().isSuperAdmin())
//               SizedBox(
//                 height: 16.sp(context),
//               )
//             else
//               Padding(
//                 padding: EdgeInsets.only(
//                   left: 16.sp(context),
//                   right: 16.sp(context),
//                   bottom: 16.sp(context),
//                   top: (widget.currentStatus == StatusType.assigned || widget.currentStatus == StatusType.inProgress || widget.currentStatus == StatusType.onHold) ? 12.sp(context) : 0.sp(context),
//                 ),
//                 child: _buildStatusButtonWidget(
//                   context,
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildWardRoomAndPriorityWidget(ThemeData theme, BuildContext context, Color textMain, Color priorityColor) {
//     return Container(
//       padding: EdgeInsets.all(14.sp(context)),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(
//                   height: 20.sp(context),
//                   child: marqueeText(
//                     text: widget.location,
//                     textStyle: TextStyle(
//                       fontSize: 15.sp(context),
//                       fontWeight: FontWeight.w700,
//                       color: textMain,
//                     ),
//                     width: context.width,
//                   ),
//                 ),

//                 Text(
//                   AppDateFormatter.format(widget.date),
//                   style: TextStyle(color: textMain, fontSize: 13.sp(context), fontWeight: FontWeight.w500),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 10.sp(context), vertical: 5.sp(context)),
//             decoration: BoxDecoration(
//               color: theme.colorScheme.surface,
//               borderRadius: BorderRadius.circular(8.sp(context)),
//               border: Border.all(color: priorityColor.withValues(alpha: 0.3)),
//             ),
//             child: Text(
//               context.tr(widget.priority),
//               style: TextStyle(
//                 color: priorityColor,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 12.sp(context),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHoldReasonWidget(BuildContext context, Color textSub, Color textMain) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(top: 12.sp(context)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             context.tr('holdReasonLbl'),
//             style: TextStyle(fontSize: 11.sp(context), color: textSub, fontWeight: FontWeight.w600),
//           ),
//           SizedBox(height: 4.sp(context)),
//           ReadMoreWidget(text: widget.holdReason, trimLine: 2, fontsize: 14.sp(context), fontColor: textMain, fontWeight: FontWeight.w600),
//         ],
//       ),
//     );
//   }

//   Widget _buildAssignedToWidget(BuildContext context, Color textSub, Color textMain) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(top: 12.sp(context)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             context.tr('assignedToLbl'),
//             style: TextStyle(fontSize: 11.sp(context), color: textSub, fontWeight: FontWeight.w600),
//           ),
//           SizedBox(height: 4.sp(context)),
//           Text(
//             widget.assignedTo,
//             style: TextStyle(fontSize: 14.sp(context), color: textMain, fontWeight: FontWeight.w600),
//           ),
//           SizedBox(height: 4.sp(context)),
//         ],
//       ),
//     );
//   }

//   Widget _buildProblemDiscriptionWidget(BuildContext context, Color textSub, Color textMain) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             context.tr('problemDescriptionLbl'),
//             style: TextStyle(fontSize: 11.sp(context), color: textSub, fontWeight: FontWeight.w600),
//           ),
//           SizedBox(height: 4.sp(context)),
//           ReadMoreWidget(text: widget.title, fontsize: 16.sp(context), fontColor: textMain, fontWeight: FontWeight.w600),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusButtonWidget(
//     BuildContext context,
//   ) {
//     if (widget.currentStatus == StatusType.onHold || widget.currentStatus == StatusType.assigned) {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           _actionButton(
//             context: context,
//             label: (widget.currentStatus == StatusType.onHold) ? 'startAgainLbl' : 'startLbl',
//             icon: Icons.play_arrow_rounded,
//             buttonColor: klStartColor,

//             onTap: () {
//               showDialog(
//                 context: context,
//                 builder: (context) => BlocProvider(
//                   create: (context) => StartTaskCubit(),
//                   child: BlocConsumer<StartTaskCubit, StartTaskState>(
//                     listener: (context, state) {
//                       if (state is StartTaskSuccess) {
//                         Navigator.pop(context);
//                         if (homeGlobalKey.currentState != null) {
//                           homeGlobalKey.currentState?.updateAnalyticsLocally(
//                             oldStatus: widget.currentStatus,
//                             newStatus: StatusType.inProgress,
//                           );
//                         }
//                         if (taskGlobalKey.currentState != null) {
//                           taskGlobalKey.currentState?.updateTaskStatusLocally(complaintId: widget.complaintId, newStatus: StatusType.inProgress);
//                         }
//                         UiUtils.showCustomSnackBar(
//                           context: context,
//                           backgroundColor: Colors.green,
//                           errorMessage: context.trRead(
//                             (widget.currentStatus == StatusType.onHold) ? 'taskStartedAgainSuccessfullyAndMovedToInProgressLbl' : 'taskStartedSuccessfullyAndMovedToInProgressLbl',
//                           ),
//                         );
//                       }
//                       if (state is StartTaskFailure) {
//                         UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: state.errorMessage);
//                       }
//                     },
//                     builder: (context, state) {
//                       return ConformationDialogWidget(
//                         isLoading: state is StartTaskProgress,
//                         onYesTap: () {
//                           context.read<StartTaskCubit>().startTask(complaintId: widget.complaintId);
//                         },
//                         text: (widget.currentStatus == StatusType.onHold) ? 'areYouSureYouWantToStartThisTaskAgainLbl' : 'areYouSurrYouWantToStartThisTaskLbl',
//                       );
//                     },
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       );
//     }

//     if (widget.currentStatus == StatusType.inProgress) {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           _actionButton(
//             context: context,
//             label: 'holdLbl',
//             icon: Icons.pause_rounded,
//             buttonColor: klHoldColor,

//             onTap: () {
//               _showHoldReasonDialog(context: context);
//             },
//           ),

//           _actionButton(
//             context: context,
//             label: 'completeLbl',
//             icon: Icons.check_circle_rounded,
//             buttonColor: klCompleteColor,

//             onTap: () {
//               CompleteTaskBottomSheet.show(context, complaintId: widget.complaintId);
//             },
//           ),
//         ],
//       );
//     }

//     if (widget.currentStatus == StatusType.completed || widget.currentStatus == StatusType.closed) {
//       return Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.symmetric(vertical: 14.sp(context)),
//             child: Container(
//               height: 1,
//               color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
//             ),
//           ),
//           GestureDetector(
//             onTap: widget.onViewSubmittedDetails,
//             child: Padding(
//               padding: EdgeInsets.symmetric(vertical: 2.sp(context)),
//               child: Row(
//                 children: [
//                   Text(
//                     context.tr('viewCompletionDetailsLbl'),
//                     style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 14.sp(context), fontWeight: FontWeight.w500),
//                   ),
//                   SizedBox(width: 4.sp(context)),
//                   Icon(Icons.arrow_forward, size: 14.sp(context), color: Theme.of(context).colorScheme.primary),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       );
//     }

//     return const SizedBox();
//   }

//   Widget _actionButton({
//     required BuildContext context,
//     required String label,
//     required IconData icon,
//     required Color buttonColor,

//     required VoidCallback onTap,
//   }) {
//     return CustomButtonWidget(
//       height: 36.sp(context),
//       width: (context.width / 2) - 44.sp(context),
//       onTap: onTap,
//       icon: icon,
//       iconsize: 16.sp(context),
//       bordercolor: buttonColor,
//       fontSize: 14.sp(context),
//       textColor: buttonColor,
//       butttonColor: buttonColor.withValues(alpha: 0.1),

//       text: context.tr(label),
//     );
//   }
// }
