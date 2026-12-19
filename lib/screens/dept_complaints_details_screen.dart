import 'package:complain_management/cubit/close_complaints_cubit.dart';
import 'package:complain_management/cubit/get_department_complaints_cubit.dart';
import 'package:complain_management/cubit/reopen_complaints_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/screens/dept_complaints_screen.dart';
import 'package:complain_management/screens/widgets/activity_timeline_widget.dart';

import 'package:complain_management/screens/widgets/complaint_summery_widget.dart';
import 'package:complain_management/screens/widgets/complaitant_details_widget.dart';
import 'package:complain_management/screens/widgets/complaitant_media_widget.dart';
import 'package:complain_management/screens/widgets/details_section_widget.dart';
import 'package:complain_management/screens/widgets/technician_proof_media_widget.dart';
import 'package:complain_management/utils/date_formatter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final deptComplaintDetailsGlobalKey = GlobalKey<DeptComplaintsDetailsScreenState>();

class DeptComplaintsDetailsScreen extends StatefulWidget {
  const DeptComplaintsDetailsScreen({
    this.complaint,
    this.complaintId = 0,
    super.key,
  });

  final ComplaintListModel? complaint;
  final int? complaintId;

  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments as Map<String, dynamic>?;
    return MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => CloseComplaintsCubit()),
          BlocProvider(create: (context) => ReopenComplaintsCubit()),
          BlocProvider(create: (context) => GetDepartmentComplaintsCubit()),
        ],
        child: DeptComplaintsDetailsScreen(
          key: deptComplaintDetailsGlobalKey,
          complaint: args?['complaint'] as ComplaintListModel?,
          complaintId: args?['complaintId'] as int? ?? 0,
        ),
      ),
    );
  }

  @override
  State<DeptComplaintsDetailsScreen> createState() => DeptComplaintsDetailsScreenState();
}

class DeptComplaintsDetailsScreenState extends State<DeptComplaintsDetailsScreen> {
  final ValueNotifier<ComplaintListModel?> _complaintNotifier = ValueNotifier<ComplaintListModel?>(null);

  bool isComplaintActive(int complaintId) {
    return mounted && _complaintNotifier.value?.id == complaintId;
  }

  void changeComplaintStatus(StatusType status) {
    if (!mounted) return;

    final complaint = _complaintNotifier.value;

    if (complaint == null) return;

    _complaintNotifier.value = complaint.copyWith(
      status: status,
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.complaint != null) {
      _complaintNotifier.value = widget.complaint;
    }

    if (widget.complaint == null && widget.complaintId != null && widget.complaintId != 0) {
      context.read<GetDepartmentComplaintsCubit>().getDepartmentComplaints(
        complaintId: widget.complaintId!,
      );
    }
  }

  @override
  void dispose() {
    _complaintNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppbar(context),

      body: ValueListenableBuilder(
        valueListenable: _complaintNotifier,
        builder: (context, currentComplaint, child) {
          return BlocConsumer<GetDepartmentComplaintsCubit, GetDepartmentComplaintsState>(
            listener: (context, state) {
              if (state is GetDepartmentComplaintsFetchSuccess && state.departmentComplaints.isNotEmpty) {
                _complaintNotifier.value = state.departmentComplaints.first;
              }
            },
            builder: (context, state) {
              if (currentComplaint != null) {
                return _buildMainContent(
                  context,
                  currentComplaint,
                );
              }

              if (state is GetDepartmentComplaintsFetchProgress) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (state is GetDepartmentComplaintsFetchFailure) {
                return Center(
                  child: CustomErrorWidget(
                    errorMessage: state.errorMessage,
                    onRetry: () {
                      if (widget.complaintId != null && widget.complaintId != 0) {
                        context.read<GetDepartmentComplaintsCubit>().getDepartmentComplaints(
                          complaintId: widget.complaintId!,
                        );
                      }
                    },
                  ),
                );
              }

              return const SizedBox();
            },
          );
        },
      ),
    );
  }

  AppBar _buildAppbar(BuildContext context) {
    return AppBar(
      title: Text(context.tr('complaintsDetailsLbl')),
      actions: [
        ValueListenableBuilder(
          valueListenable: _complaintNotifier,
          builder: (context, currentComplaint, child) {
            return IconButton(
              icon: Icon(Icons.chat, size: 20.sp(context)),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  Routes.discussionCommunicationScreen,
                  arguments: {'complaintId': currentComplaint?.id, 'status': currentComplaint?.status},
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildMainContent(BuildContext context, ComplaintListModel complaint) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(16.sp(context)),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  ComplaintSummaryWidget(
                    referenceNumber: complaint.referenceNumber,
                    createdAt: AppDateFormatter.format(complaint.createdAt),
                    priority: complaint.priority.label,
                    status: complaint.status.label,
                    statusColor: complaint.status.color,
                    assignedTo: complaint.assignedTo,
                    priorityColor: complaint.priority.color,
                    showAssignedTo: complaint.assignedTo.isNotEmpty,
                  ),
                  //_buildComplaintSummaryCard(context, complaint),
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
                  ComplaitantDetailsWidget(
                    context: context,
                    complaint: complaint,
                  ),
                  //_buildDetailsWidget(context, complaint),
                  if (complaint.images.isNotEmpty || complaint.video.isNotEmpty || complaint.audio.isNotEmpty) ...[
                    ComplaitantMediaWidget(
                      images: complaint.images,
                      videoUrl: complaint.video,
                      audioUrl: complaint.audio,
                    ),
                  ],

                  //_buildComplaintMediaWidget(context, complaint),
                  if (complaint.technicianImages.isNotEmpty || complaint.technicianVideo.isNotEmpty) ...[
                    TechnicianProofMediaWidget(
                      images: complaint.technicianImages,
                      videoUrl: complaint.technicianVideo,
                    ),
                  ],

                  //_buildTechniciamProofWidget(context, complaint),
                  if (complaint.activityTimeline.isNotEmpty) ...[
                    SizedBox(height: 16.sp(context)),
                    _buildActivityTimelineWidget(context, complaint),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (!context.read<UserDetailsCubit>().isSuperAdmin())
          if (complaint.status != StatusType.closed) _buildCloseButton(context, complaint) else _buildReopenButton(context, complaint),
      ],
    );
  }

  Widget _buildActivityTimelineWidget(BuildContext context, ComplaintListModel complaint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (complaint.activityTimeline.isNotEmpty) ...[
          Text(
            context.tr('activityTimelineLbl'),
            style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.3),
          ),

          SizedBox(height: 10.sp(context)),
          ActivityTimelineWidget(activityTimeline: complaint.activityTimeline),
        ],
      ],
    );
  }

  Widget _buildCloseButton(BuildContext context, ComplaintListModel complaint) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(bottom: 16.sp(context)),
      child: BlocConsumer<CloseComplaintsCubit, CloseComplaintsState>(
        listener: (context, state) {
          if (state is CloseComplaintsSuccess) {
            if (deptComplaintsGlobalKey.currentState != null) {
              deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(complaintId: complaint.id, newStatus: StatusType.closed);
            }
            Navigator.pop(context);
          }
          if (state is CloseComplaintsFailure) {
            UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: state.errorMessage);
          }
        },
        builder: (context, state) {
          return CustomButtonWidget(
            height: 45.sp(context),
            isLoading: state is CloseComplaintsProgress,
            width: context.width,
            onTap: () {
              context.read<CloseComplaintsCubit>().closeComplaints(complaintId: complaint.id);
            },
            text: context.tr('closeLbl'),
          );
        },
      ),
    );
  }

  Widget _buildReopenButton(BuildContext context, ComplaintListModel complaint) {
    return Padding(
      padding: EdgeInsets.all(16.sp(context)),
      child: BlocConsumer<ReopenComplaintsCubit, ReopenComplaintsState>(
        listener: (context, state) {
          if (state is ReopenComplaintsSuccess) {
            if (deptComplaintsGlobalKey.currentState != null) {
              deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(complaintId: complaint.id, newStatus: StatusType.open);
            }
            Navigator.pop(context);
          }
          if (state is ReopenComplaintsFailure) {
            UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: state.errorMessage);
          }
        },
        builder: (context, state) {
          return CustomButtonWidget(
            height: 45.sp(context),
            isLoading: state is ReopenComplaintsProgress,
            width: context.width,
            onTap: () {
              context.read<ReopenComplaintsCubit>().reopenComplaints(complaintId: complaint.id);
            },
            text: context.tr('reopenLbl'),
          );
        },
      ),
    );
  }

  // Widget _buildComplaintMediaWidget(BuildContext context, ComplaintListModel complaint) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       if (_hasComplaintMedia(complaint)) ...[
  //         SizedBox(height: 16.sp(context)),
  //         _buildSectionHeader('complaintMediaLbl'),
  //         SizedBox(height: 10.sp(context)),
  //         AttachmentsWidget(
  //           images: complaint.images,

  //           videoUrl: complaint.video,
  //           audioUrl: complaint.audio,
  //         ),
  //       ],
  //     ],
  //   );
  // }

  // bool _hasComplaintMedia(ComplaintListModel complaint) {
  //   return complaint.images.isNotEmpty || complaint.video.isNotEmpty || complaint.audio.isNotEmpty;
  // }

  // bool _hasTechnicianProof(ComplaintListModel complaint) {
  //   return complaint.technicianImages.isNotEmpty || complaint.technicianVideo.isNotEmpty;
  // }

  // Widget _buildTechniciamProofWidget(BuildContext context, ComplaintListModel complaint) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       if (_hasTechnicianProof(complaint)) ...[
  //         SizedBox(height: 16.sp(context)),
  //         _buildSectionHeader('technicianProofLbl'),
  //         SizedBox(height: 10.sp(context)),
  //         AttachmentsWidget(technicianImages: complaint.technicianImages, videoUrl: complaint.technicianVideo),
  //       ],
  //     ],
  //   );
  // }

  // Widget _buildDetailsWidget(BuildContext context, ComplaintListModel complaint) {
  //   final locationName = [
  //     if (complaint.wardName.isNotEmpty) complaint.wardName,
  //     if (complaint.roomName.isNotEmpty) complaint.roomName,
  //   ].join(' ');

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       _buildSectionHeader('detailsLbl'),
  //       SizedBox(height: 10.sp(context)),
  //       _buildCardWrapper(
  //         child: Column(
  //           children: [
  //             _buildDetailItem(context: context, icon: Icons.apartment_rounded, label: context.tr('departmentLbl'), value: complaint.departmentName),
  //             if (locationName.isNotEmpty || complaint.bedName.isNotEmpty) ...[
  //               Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
  //                 child: Divider(height: 1, color: Theme.of(context).colorScheme.outline),
  //               ),
  //               _buildLocationRow(
  //                 context: context,
  //                 location: locationName.isNotEmpty ? locationName : '-',
  //                 bed: complaint.bedName.isNotEmpty ? complaint.bedName : '-',
  //               ),
  //             ],
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
  //               child: Divider(height: 1, color: Theme.of(context).colorScheme.outline),
  //             ),
  //             _buildDetailItem(context: context, icon: Icons.note_alt_outlined, label: context.tr('problemDescriptionLbl'), value: complaint.description),
  //             if (complaint.completionNote.isNotEmpty) ...[
  //               Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
  //                 child: Divider(height: 1, color: Theme.of(context).colorScheme.outline),
  //               ),
  //               _buildDetailItem(context: context, icon: Icons.task_alt_outlined, label: context.tr('completionNoteLbl'), value: complaint.completionNote),
  //             ],
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildSectionHeader(String title) {
  //   return Text(
  //     context.tr(title),
  //     style: TextStyle(fontSize: 16.sp(context), fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.5),
  //   );
  // }

  // Widget _buildCardWrapper({required Widget child}) {
  //   return Container(
  //     width: double.infinity,
  //     decoration: BoxDecoration(
  //       color: Theme.of(context).colorScheme.surface,
  //       borderRadius: BorderRadius.circular(16),
  //       border: Border.all(color: Theme.of(context).colorScheme.outline),
  //       boxShadow: [
  //         BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
  //       ],
  //     ),
  //     child: child,
  //   );
  // }

  // Widget _buildComplaintSummaryCard(BuildContext context, ComplaintListModel complaint) {
  //   final colorScheme = Theme.of(context).colorScheme;

  //   return Container(
  //     width: double.infinity,
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [colorScheme.primary.withValues(alpha: 0.15), colorScheme.primary.withValues(alpha: 0.08)]),
  //       borderRadius: BorderRadius.circular(20),
  //       border: Border.all(color: colorScheme.outline),
  //     ),
  //     child: Padding(
  //       padding: EdgeInsets.all(18.sp(context)),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       complaint.referenceNumber,
  //                       style: TextStyle(fontSize: 20.sp(context), fontWeight: FontWeight.w800, color: colorScheme.onSurface),
  //                     ),
  //                     SizedBox(height: 6.sp(context)),
  //                     Row(
  //                       children: [
  //                         Icon(Icons.calendar_today_outlined, size: 14.sp(context), color: colorScheme.onSurfaceVariant),
  //                         SizedBox(width: 6.sp(context)),
  //                         Text(
  //                           AppDateFormatter.format(complaint.createdAt),
  //                           style: TextStyle(fontSize: 13.sp(context), color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               SizedBox(width: 12.sp(context)),
  //               _buildStatusBadge(context, complaint),
  //             ],
  //           ),

  //           SizedBox(height: 12.sp(context)),

  //           Divider(height: 1, color: colorScheme.outline),

  //           SizedBox(height: 14.sp(context)),

  //           Row(
  //             children: [
  //               Expanded(
  //                 child: _buildSummaryItem(
  //                   context,
  //                   icon: Icons.flag_outlined,
  //                   label: context.tr('priorityLbl'),
  //                   child: _buildPriorityBadge(context, complaint),
  //                 ),
  //               ),

  //               Container(
  //                 width: 1,
  //                 height: 38.sp(context),
  //                 margin: EdgeInsets.symmetric(horizontal: 14.sp(context)),
  //                 color: colorScheme.outline,
  //               ),

  //               Expanded(
  //                 child: _buildSummaryItem(
  //                   context,
  //                   icon: Icons.person_outline_rounded,
  //                   label: context.tr('addedByLbl'),
  //                   value: complaint.addedBy,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildSummaryItem(BuildContext context, {required IconData icon, required String label, String? value, Widget? child}) {
  //   final colorScheme = Theme.of(context).colorScheme;

  //   return Row(
  //     children: [
  //       Container(
  //         width: 36.sp(context),
  //         height: 36.sp(context),
  //         decoration: BoxDecoration(color: colorScheme.surface.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(10)),
  //         child: Icon(icon, size: 18.sp(context), color: colorScheme.primary),
  //       ),
  //       SizedBox(width: 9.sp(context)),
  //       Flexible(
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Text(
  //               label,
  //               maxLines: 1,
  //               overflow: TextOverflow.ellipsis,
  //               style: TextStyle(fontSize: 11.sp(context), color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
  //             ),
  //             SizedBox(height: 3.sp(context)),
  //             if (child != null)
  //               child
  //             else
  //               Text(
  //                 value ?? '-',
  //                 maxLines: 1,
  //                 overflow: TextOverflow.ellipsis,
  //                 style: TextStyle(fontSize: 13.sp(context), color: colorScheme.onSurface, fontWeight: FontWeight.w700),
  //               ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildDetailItem({required BuildContext context, required IconData icon, required String label, required String value}) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 12.sp(context)),
  //     child: Row(
  //       children: [
  //         Container(
  //           width: 40.sp(context),
  //           height: 40.sp(context),
  //           decoration: BoxDecoration(
  //             color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
  //             borderRadius: BorderRadius.circular(10.sp(context)),
  //           ),
  //           child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20.sp(context)),
  //         ),
  //         SizedBox(width: 14.sp(context)),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 label,
  //                 style: TextStyle(fontSize: 14.sp(context), color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6), fontWeight: FontWeight.w500),
  //               ),
  //               SizedBox(height: 2.sp(context)),
  //               ReadMoreWidget(text: value, trimLine: 2, fontsize: 16.sp(context), fontColor: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildLocationRow({required BuildContext context, required String location, required String bed}) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 12.sp(context)),
  //     child: Row(
  //       children: [
  //         Container(
  //           width: 40.sp(context),
  //           height: 40.sp(context),
  //           decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(10.sp(context))),
  //           child: Icon(Icons.location_on_outlined, color: Theme.of(context).colorScheme.primary, size: 20.sp(context)),
  //         ),
  //         SizedBox(width: 14.sp(context)),
  //         Expanded(
  //           flex: 3,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 context.tr('locationLbl'),
  //                 style: TextStyle(fontSize: 13.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4), fontWeight: FontWeight.w500),
  //               ),
  //               SizedBox(height: 2.sp(context)),
  //               Text(
  //                 location,
  //                 style: TextStyle(fontSize: 15.sp(context), fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
  //               ),
  //             ],
  //           ),
  //         ),
  //         Container(
  //           height: 28.sp(context),
  //           width: 1,
  //           color: Theme.of(context).colorScheme.outline,
  //           margin: EdgeInsets.symmetric(horizontal: 12.sp(context)),
  //         ),
  //         Expanded(
  //           flex: 2,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 context.tr('bedLbl'),
  //                 style: TextStyle(fontSize: 12.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4), fontWeight: FontWeight.w500),
  //               ),
  //               SizedBox(height: 2.sp(context)),
  //               Text(
  //                 bed,
  //                 style: TextStyle(fontSize: 14.sp(context), fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildStatusBadge(BuildContext context, ComplaintListModel complaint) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 10.sp(context), vertical: 4.sp(context)),
  //     decoration: BoxDecoration(color: complaint.status.color, borderRadius: BorderRadius.circular(8.sp(context))),
  //     child: Text(
  //       context.tr(complaint.status.label),
  //       style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 11.sp(context), fontWeight: FontWeight.bold),
  //     ),
  //   );
  // }

  // Widget _buildPriorityBadge(BuildContext context, ComplaintListModel complaint) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 8.sp(context), vertical: 4.sp(context)),
  //     decoration: BoxDecoration(color: complaint.priority.color, borderRadius: BorderRadius.circular(6.sp(context))),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Icon(Icons.flag_outlined, size: 14.sp(context), color: Theme.of(context).colorScheme.onPrimary),
  //         SizedBox(width: 4.sp(context)),
  //         Text(
  //           context.tr(complaint.priority.label),
  //           style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 12.sp(context), fontWeight: FontWeight.w600),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
