import 'package:complain_management/cubit/hold_task_cubit.dart';
import 'package:complain_management/cubit/start_task_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/screens/home_page.dart';
import 'package:complain_management/screens/task_screen.dart';
import 'package:complain_management/screens/widgets/activity_timeline_widget.dart';
import 'package:complain_management/screens/widgets/complaint_summery_widget.dart';
import 'package:complain_management/screens/widgets/complaitant_details_widget.dart';
import 'package:complain_management/screens/widgets/complaitant_media_widget.dart';
import 'package:complain_management/screens/widgets/complete_task_bottomsheet.dart';
import 'package:complain_management/screens/widgets/details_section_widget.dart';
import 'package:complain_management/screens/widgets/technician_proof_media_widget.dart';
import 'package:complain_management/theme/colors.dart';
import 'package:complain_management/utils/date_formatter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/confirmation_dialog_widget.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final taskDetailsGlobalKey = GlobalKey<TaskDetailsScreenState>();

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({required this.complaint, super.key});

  final ComplaintListModel complaint;

  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments as Map<String, dynamic>?;

    return MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => StartTaskCubit()),
          BlocProvider(create: (_) => HoldTaskCubit()),
        ],
        child: TaskDetailsScreen(
          key: taskDetailsGlobalKey,
          complaint: args?['complaint'] as ComplaintListModel,
        ),
      ),
    );
  }

  @override
  State<TaskDetailsScreen> createState() => TaskDetailsScreenState();
}

class TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late ComplaintListModel complaint;
  final TextEditingController reasonController = TextEditingController();
  final GlobalKey<FormState> _holdFormKey = GlobalKey<FormState>();
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    complaint = widget.complaint;
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  void _updateComplaintLocally({
    required StatusType status,
    String? holdReason,
    String? completionNote,
    List<TechnicianImageModel>? proofImages,
    String? videoUrl,
  }) {
    setState(() {
      complaint.status = status;

      if (holdReason != null) {
        complaint.holdReason = holdReason;
      }

      if (completionNote != null) {
        complaint.completionNote = completionNote;
      }

      if (proofImages != null) {
        complaint.technicianImages = proofImages;
      }

      if (videoUrl != null) {
        complaint.technicianVideo = videoUrl;
      }
    });
  }

  void _startTask() {
    final isStartingAgain = complaint.status == StatusType.onHold;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: context.read<StartTaskCubit>(),
          child: BlocConsumer<StartTaskCubit, StartTaskState>(
            listener: (context, state) {
              if (state is StartTaskSuccess) {
                Navigator.pop(dialogContext);

                _updateComplaintLocally(status: StatusType.inProgress, holdReason: '');

                if (taskGlobalKey.currentState != null) {
                  taskGlobalKey.currentState?.updateTaskStatusLocally(
                    complaintId: complaint.id,
                    newStatus: StatusType.inProgress,
                  );
                }

                if (homeGlobalKey.currentState != null) {
                  homeGlobalKey.currentState?.updateAnalyticsLocally(
                    oldStatus: complaint.status,
                    newStatus: StatusType.inProgress,
                  );
                }

                UiUtils.showCustomSnackBar(
                  context: context,
                  backgroundColor: Colors.green,
                  errorMessage: context.trRead(
                    isStartingAgain ? 'taskStartedAgainSuccessfullyAndMovedToInProgressLbl' : 'taskStartedSuccessfullyAndMovedToInProgressLbl',
                  ),
                );
              }

              if (state is StartTaskFailure) {
                UiUtils.showCustomSnackBar(
                  context: context,
                  backgroundColor: Colors.red,
                  errorMessage: state.errorMessage,
                );
              }
            },
            builder: (context, state) {
              return ConformationDialogWidget(
                isLoading: state is StartTaskProgress,
                onYesTap: () {
                  context.read<StartTaskCubit>().startTask(
                    complaintId: complaint.id,
                  );
                },
                text: isStartingAgain ? 'areYouSureYouWantToStartThisTaskAgainLbl' : 'areYouSurrYouWantToStartThisTaskLbl',
              );
            },
          ),
        );
      },
    );
  }

  void _showHoldReasonDialog() {
    reasonController.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: context.read<HoldTaskCubit>(),
          child: BlocConsumer<HoldTaskCubit, HoldTaskState>(
            listener: (context, state) {
              if (state is HoldTaskSuccess) {
                Navigator.pop(dialogContext);

                _updateComplaintLocally(
                  status: StatusType.onHold,
                  holdReason: state.holdReason,
                );

                if (taskGlobalKey.currentState != null) {
                  taskGlobalKey.currentState?.updateTaskStatusLocally(
                    complaintId: complaint.id,
                    newStatus: StatusType.onHold,
                    holdReason: state.holdReason,
                  );
                }

                if (homeGlobalKey.currentState != null) {
                  homeGlobalKey.currentState?.updateAnalyticsLocally(
                    oldStatus: StatusType.inProgress,
                    newStatus: StatusType.onHold,
                  );
                }

                reasonController.clear();

                UiUtils.showCustomSnackBar(
                  context: context,
                  backgroundColor: Colors.green,
                  errorMessage: context.trRead('taskPutOnHoldSuccessfullyAndMovedToOnHoldLbl'),
                );
              }

              if (state is HoldTaskFailure) {
                UiUtils.showCustomSnackBar(
                  context: context,
                  backgroundColor: Colors.red,
                  errorMessage: state.errorMessage,
                );
              }
            },
            builder: (context, state) {
              return AlertDialog(
                title: Text(
                  context.tr('pleaseEnterReasonToPutThisTaskOnHoldLbl'),
                  style: TextStyle(
                    fontSize: 17.sp(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: Form(
                  key: _holdFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        controller: reasonController,
                        maxLines: 3,
                        textColor: Theme.of(context).colorScheme.onSurface,
                        hintText: context.trRead('enterHoldReasonLbl'),
                        borderColor: Theme.of(context).colorScheme.outline,
                        borderType: CustomTextFormFieldBorder.outline,
                        fillColor: Theme.of(context).colorScheme.surface,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.trRead('pleaseEnterReasonLbl');
                          }

                          return null;
                        },
                      ),
                      SizedBox(height: 16.sp(context)),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButtonWidget(
                              height: 42,
                              borderRadius: 12,
                              width: context.width,
                              onTap: () {
                                Navigator.pop(dialogContext);
                              },
                              text: context.tr('cancelLbl'),
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(width: 10.sp(context)),
                          Expanded(
                            child: CustomButtonWidget(
                              height: 42,
                              borderRadius: 12,
                              width: context.width,
                              isLoading: state is HoldTaskProgress,
                              onTap: () {
                                if (!(_holdFormKey.currentState?.validate() ?? false)) {
                                  return;
                                }

                                context.read<HoldTaskCubit>().holdTask(
                                  complaintId: complaint.id,
                                  holdReason: reasonController.text.trim(),
                                );
                              },
                              text: context.tr('submitLbl'),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _completeTask() async {
    if (_isCompleting) return;

    setState(() {
      _isCompleting = true;
    });

    final result = await CompleteTaskBottomSheet.show(context, complaintId: complaint.id);

    if (!mounted) return;

    setState(() {
      _isCompleting = false;
    });

    if (result == null) return;

    final oldStatus = complaint.status;

    _updateComplaintLocally(
      status: StatusType.completed,
      completionNote: result.completionNote,
      proofImages: result.proofImages,
      videoUrl: result.videoUrl,
    );

    // Update task list
    taskGlobalKey.currentState?.updateTaskStatusLocally(
      complaintId: complaint.id,
      newStatus: StatusType.completed,
      completionNote: result.completionNote,
      proofImages: result.proofImages,
      videoUrl: result.videoUrl,
    );

    // Update home analytics
    homeGlobalKey.currentState?.updateAnalyticsLocally(
      oldStatus: oldStatus,
      newStatus: StatusType.completed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('taskDetailsLbl')),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.sp(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ComplaintSummaryWidget(
                    referenceNumber: complaint.referenceNumber,
                    createdAt: AppDateFormatter.format(complaint.createdAt),
                    priority: complaint.priority.label,
                    priorityColor: complaint.priority.color,
                    status: complaint.status.label,
                    statusColor: complaint.status.color,
                    assignedTo: complaint.assignedTo,
                    showAssignedTo: context.read<UserDetailsCubit>().isSuperAdmin(),
                  ),
                  SizedBox(height: 16.sp(context)),
                  DetailsSectionWidget(
                    context: context,
                    department: complaint.departmentName,
                    description: complaint.description,
                    ward: complaint.wardName,
                    room: complaint.roomName,
                    bed: complaint.bedName,
                    holdReason: complaint.holdReason,
                    completionNote: complaint.completionNote,
                    showHoldReason: complaint.status == StatusType.onHold,
                    showCompletionNote: complaint.status == StatusType.completed,
                  ),

                  if (context.read<UserDetailsCubit>().isSuperAdmin()) ...[
                    ComplaitantDetailsWidget(
                      context: context,
                      complaint: complaint,
                    ),
                  ],

                  if (complaint.images.isNotEmpty || complaint.video.isNotEmpty || complaint.audio.isNotEmpty) ...[
                    ComplaitantMediaWidget(
                      images: complaint.images,
                      videoUrl: complaint.video,
                      audioUrl: complaint.audio,
                    ),
                  ],
                  if (complaint.technicianImages.isNotEmpty || complaint.technicianVideo.isNotEmpty) ...[
                    TechnicianProofMediaWidget(
                      images: complaint.technicianImages,
                      videoUrl: complaint.technicianVideo,
                    ),
                  ],

                  if (complaint.activityTimeline.isNotEmpty && context.read<UserDetailsCubit>().isSuperAdmin()) ...[
                    SizedBox(height: 16.sp(context)),
                    _buildActivityTimelineWidget(context, complaint),
                  ],
                ],
              ),
            ),
          ),

          _buildBottomActionArea(context, complaint),
        ],
      ),
    );
  }

  Widget _buildActivityTimelineWidget(BuildContext context, ComplaintListModel complaint) {
    if (complaint.activityTimeline.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('activityTimelineLbl'),
          style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.3),
        ),

        SizedBox(height: 10.sp(context)),

        ActivityTimelineWidget(activityTimeline: complaint.activityTimeline),
      ],
    );
  }

  Widget _buildBottomActionArea(BuildContext context, ComplaintListModel complaint) {
    if (context.read<UserDetailsCubit>().isSuperAdmin()) {
      return const SizedBox();
    }

    return Padding(
      padding: (complaint.status != StatusType.completed) ? EdgeInsets.all(16.sp(context)) : EdgeInsets.zero,

      child: _buildStatusButtonWidget(context),
    );
  }

  Widget _buildStatusButtonWidget(BuildContext context) {
    if (complaint.status == StatusType.assigned || complaint.status == StatusType.onHold) {
      return _buildStartButton(context);
    }

    if (complaint.status == StatusType.inProgress) {
      return Row(
        children: [
          Expanded(
            child: _actionButton(context: context, label: 'holdLbl', icon: Icons.pause_rounded, buttonColor: klHoldColor, onTap: _showHoldReasonDialog),
          ),
          SizedBox(width: 12.sp(context)),
          Expanded(
            child: _actionButton(context: context, label: 'completeLbl', icon: Icons.check_circle_rounded, buttonColor: klCompleteColor, onTap: _completeTask, isLoading: _isCompleting),
          ),
        ],
      );
    }

    return const SizedBox();
  }

  Widget _buildStartButton(BuildContext context) {
    final isStartingAgain = complaint.status == StatusType.onHold;

    return _actionButton(
      context: context,
      label: isStartingAgain ? 'startAgainLbl' : 'startLbl',
      icon: Icons.play_arrow_rounded,
      buttonColor: Theme.of(context).colorScheme.primary,
      onTap: _startTask,
    );
  }

  Widget _actionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color buttonColor,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return CustomButtonWidget(
      height: 44.sp(context),
      width: double.infinity,
      onTap: onTap,
      isLoading: isLoading,
      icon: icon,
      iconsize: 18.sp(context),
      bordercolor: buttonColor,
      fontSize: 14,
      textColor: Theme.of(context).colorScheme.onPrimary,
      butttonColor: buttonColor,
      text: context.tr(label),
    );
  }
}


// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/widgets/custom_image_widget.dart';

// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/routes/routes.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/widgets/read_more_widget.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';


// class TaskDetailsScreen extends StatefulWidget {
//   const TaskDetailsScreen({
//     required this.complaintantName,
//     required this.complaintantPhone,
//     required this.complaintDescription,
//     required this.departmentName,
//     required this.audioUrl,
//     required this.videoUrl,
//     required this.images,
//     super.key,
//   });
//   final String complaintantName;
//   final String complaintantPhone;
//   final String complaintDescription;
//   final String departmentName;

//   final String audioUrl;
//   final String videoUrl;
//   final List<ImageModel> images;

//   @override
//   State<TaskDetailsScreen> createState() => _ViewDetailsScreenState();
//   static Route<dynamic>? route(RouteSettings settings) {
//     final args = settings.arguments! as Map<String, dynamic>;

//     return CupertinoPageRoute(
//       builder: (_) => TaskDetailsScreen(
//         complaintantName: args['complaintantName'] as String,
//         complaintantPhone: args['complaintantPhone'] as String,
//         complaintDescription: args['complaintDescription'] as String,
//         departmentName: args['departmentName'] as String,
//         audioUrl: args['audioUrl'] as String,
//         videoUrl: args['videoUrl'] as String,
//         images: args['images'] as List<ImageModel>,
//       ),
//     );
//   }
// }

// class _ViewDetailsScreenState extends State<TaskDetailsScreen> {
  

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(context.tr('detailsLbl')),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TicketDetailsMainCard(
//               department: widget.departmentName,
//               personName: widget.complaintantName,
//               mobileNumber: widget.complaintantPhone,
//               description: widget.complaintDescription,
//             ),

//             SizedBox(height: 12.sp(context)),
//             if (widget.images.isNotEmpty) ...[
//               _buildMGalleryCard(),
//               SizedBox(height: 12.sp(context)),
//             ],
//             if (widget.videoUrl.isNotEmpty) ...[
//               _buildVideoCard(),
//               SizedBox(height: 12.sp(context)),
//             ],
//             if (widget.audioUrl.isNotEmpty) ...[
//               _buildAudioCard(),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   // video Recording Card
//   Widget _buildVideoCard() {
//     final theme = Theme.of(context);
//     return GestureDetector(
//       onTap: () {
//         Navigator.pushNamed(
//           context,
//           Routes.customVideoPlayer,
//           arguments: {
//             'videoUrl': widget.videoUrl,
//           },
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: theme.colorScheme.surface,
//           borderRadius: BorderRadius.circular(24.sp(context)),
//           border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
//         ),
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.all(16.sp(context)),
//               child: Row(
//                 children: [
//                   Icon(Icons.videocam_outlined, color: theme.colorScheme.onSurface, size: 24.sp(context)),
//                   SizedBox(width: 8.sp(context)),
//                   Text(
//                     context.tr('videoRecordingLbl'),
//                     //'Video Recording',
//                     style: TextStyle(
//                       fontSize: 16.sp(context),
//                       fontWeight: FontWeight.bold,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               margin: EdgeInsets.only(left: 12.sp(context), right: 12.sp(context), bottom: 12.sp(context)),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8.sp(context)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 40.sp(context),
//                     height: 40.sp(context),
//                     decoration: BoxDecoration(
//                       color: theme.primaryColor,
//                       borderRadius: BorderRadius.circular(8.sp(context)),
//                     ),
//                     child: Icon(Icons.play_arrow, color: theme.colorScheme.onPrimary, size: 28.sp(context)),
//                   ),
//                   SizedBox(width: 14.sp(context)),
//                   Expanded(
//                     child: Text(widget.videoUrl),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   //  Gallery Card
//   Widget _buildMGalleryCard() {
//     final theme = Theme.of(context);
//     return Container(
//       padding: EdgeInsets.all(16.sp(context)),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: BorderRadius.circular(24.sp(context)),
//         border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.image_outlined, color: theme.colorScheme.onSurface, size: 24.sp(context)),
//                   SizedBox(width: 8.sp(context)),
//                   Text(
//                     context.tr('imageGalleryLbl'),
//                     style: TextStyle(
//                       fontSize: 16.sp(context),
//                       fontWeight: FontWeight.bold,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           SizedBox(height: 16.sp(context)),

//           _buildImageListView(
//             imageList: widget.images,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageListView({required List<ImageModel> imageList}) {
//     return SizedBox(
//       height: 90.sp(context),
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         itemCount: imageList.length,
//         separatorBuilder: (_, _) => SizedBox(width: 8.sp(context)),
//         itemBuilder: (context, index) {
//           final img = imageList[index];

//           return GestureDetector(
//             onTap: () {
//               Navigator.pushNamed(
//                 context,
//                 Routes.fullScreenImageViewer,
//                 arguments: {
//                   'images': imageList.map((e) => e.image).toList(),
//                   'initialIndex': index,
//                 },
//               );
//             },
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(12.sp(context)),
//               child: CustomImageWidget(
//                 imagePath: img.image,
//                 height: 90.sp(context),
//                 width: 110.sp(context),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   //  Audio  Card
//   Widget _buildAudioCard() {
//     final theme = Theme.of(context);

//     if (widget.audioUrl.isEmpty) {
//       return const SizedBox();
//     }

//     return Container(
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: BorderRadius.circular(24.sp(context)),
//         border: Border.all(
//           color: theme.colorScheme.primary.withValues(alpha: 0.15),
//         ),
//       ),
//       child: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(16.sp(context)),
//             child: Row(
//               children: [
//                 Icon(Icons.mic_none_outlined, color: theme.colorScheme.onSurface, size: 24.sp(context)),
//                 SizedBox(width: 8.sp(context)),
//                 Text(
//                   context.tr('audioRecordingLbl'),
//                   style: TextStyle(
//                     fontSize: 16.sp(context),
//                     fontWeight: FontWeight.bold,
//                     color: theme.colorScheme.onSurface,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           Padding(
//             padding: EdgeInsets.fromLTRB(16.sp(context), 0, 16.sp(context), 16.sp(context)),
//             child: Row(
//               children: [
//                 GestureDetector(
//                   onTap: () async {
//                     final uri = Uri.parse(widget.audioUrl);
                    
//                   },
//                   child: Container(
//                     width: 42.sp(context),
//                     height: 42.sp(context),
//                     decoration: BoxDecoration(
//                       color: theme.primaryColor,
//                       borderRadius: BorderRadius.circular(10.sp(context)),
//                     ),
//                     child: Icon(
//                       Icons.play_arrow,
//                       color: theme.colorScheme.onPrimary,
//                       size: 28.sp(context),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 14.sp(context)),

//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       LinearProgressIndicator(
//                         value: 0.4,
//                         color: theme.primaryColor,
//                         backgroundColor: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
//                       ),
//                       SizedBox(height: 6.sp(context)),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('00:00', style: TextStyle(fontSize: 12.sp(context))),
//                           Text('Audio', style: TextStyle(fontSize: 12.sp(context))),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class TicketDetailsMainCard extends StatelessWidget {
//   const TicketDetailsMainCard({
//     required this.department,
//     required this.personName,
//     required this.mobileNumber,
//     required this.description,
//     super.key,
//   });

//   final String department;
//   final String personName;
//   final String mobileNumber;
//   final String description;

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Container(
//       padding: EdgeInsets.all(16.sp(context)),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: BorderRadius.circular(24.sp(context)),
//         border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildInfoRow(
//             context: context,
//             icon: Icons.business_outlined,
//             iconBg: const Color(0xFFEEF2FF),
//             iconColor: const Color(0xFF4F46E5),
//             title: 'departmentLbl',
//             value: department,
//           ),
//           const SizedBox(height: 16),
//           _buildInfoRow(
//             context: context,
//             icon: Icons.person_outline_rounded,
//             iconBg: const Color(0xFFF3E8FF),
//             iconColor: const Color(0xFF9333EA),
//             title: 'complainantLbl',
//             value: personName,
//           ),
//           const SizedBox(height: 16),
//           _buildInfoRow(
//             context: context,
//             icon: Icons.phone_outlined,
//             iconBg: const Color(0xFFECFDF5),
//             iconColor: const Color(0xFF059669),
//             title: 'contactNoLbl',
//             value: mobileNumber,
//           ),
//           // Description Section
//           if (description.isNotEmpty) ...[
//             Padding(
//               padding: EdgeInsets.symmetric(vertical: 16.sp(context)),
//               child: Divider(height: 1, thickness: .5, color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
//             ),

//             Text(
//               context.tr('complaintDescriptionLbl'),
//               style: TextStyle(
//                 fontSize: 16.sp(context),
//                 fontWeight: FontWeight.w600,
//                 color: theme.colorScheme.onSurface,
//               ),
//             ),
//             SizedBox(height: 6.sp(context)),
//             ReadMoreWidget(text: description, trimLine: 4, fontsize: 14.sp(context), fontColor: theme.colorScheme.onSurface.withValues(alpha: 0.85), fontWeight: FontWeight.w400),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow({
//     required BuildContext context,
//     required IconData icon,
//     required Color iconBg,
//     required Color iconColor,
//     required String title,
//     required String value,
//   }) {
//     final theme = Theme.of(context);
//     return Row(
//       children: [
//         Container(
//           padding: EdgeInsets.all(8.sp(context)),
//           decoration: BoxDecoration(
//             color: iconBg,
//             shape: BoxShape.circle,
//           ),
//           child: Icon(icon, color: iconColor, size: 20.sp(context)),
//         ),
//         SizedBox(width: 14.sp(context)),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 context.tr(title),
//                 style: TextStyle(
//                   fontSize: 12.sp(context),
//                   color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//               SizedBox(height: 2.sp(context)),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: 16.sp(context),
//                   color: theme.colorScheme.onSurface,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
