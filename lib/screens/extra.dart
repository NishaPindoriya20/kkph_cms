import 'package:complain_management/cubit/close_complaints_cubit.dart';
import 'package:complain_management/cubit/get_department_complaints_cubit.dart';
import 'package:complain_management/cubit/reopen_complaints_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/screens/dept_complaints_screen.dart';
import 'package:complain_management/screens/widgets/activity_timeline_widget.dart';
import 'package:complain_management/screens/widgets/attachment_widget.dart';
import 'package:complain_management/utils/date_formatter.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/read_more_widget.dart';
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
          BlocProvider(
            create: (context) => CloseComplaintsCubit(),
          ),
          BlocProvider(
            create: (context) => ReopenComplaintsCubit(),
          ),
          BlocProvider(
            create: (context) => GetDepartmentComplaintsCubit(),
          ),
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
      _fetchComplaint();
    }
  }

  void _fetchComplaint() {
    final complaintId = widget.complaintId;

    if (complaintId == null || complaintId == 0) return;

    context.read<GetDepartmentComplaintsCubit>().getDepartmentComplaints(
      complaintId: complaintId,
    );
  }

  @override
  void dispose() {
    _complaintNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: _buildAppBar(context),
      body: ValueListenableBuilder<ComplaintListModel?>(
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
                return _buildErrorState(
                  context,
                  state.errorMessage,
                );
              }

              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      title: Text(
        context.tr('complaintsDetailsLbl'),
        style: TextStyle(
          fontSize: 18.sp(context),
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        ValueListenableBuilder<ComplaintListModel?>(
          valueListenable: _complaintNotifier,
          builder: (context, complaint, child) {
            if (complaint == null) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: context.tr('chatLbl'),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                ),
                icon: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 20.sp(context),
                ),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    Routes.discussionCommunicationScreen,
                    arguments: {
                      'complaintId': complaint.id,
                      'status': complaint.status,
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    final userDetailsCubit = context.read<UserDetailsCubit>();

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              _fetchComplaint();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                16.sp(context),
                12.sp(context),
                16.sp(context),
                24.sp(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                    context,
                    icon: Icons.info_outline_rounded,
                    title: 'detailsLbl',
                  ),

                  SizedBox(height: 10.sp(context)),

                  _buildDetailsCard(context, complaint),

                  if (_hasComplaintMedia(complaint)) ...[
                    SizedBox(height: 20.sp(context)),
                    _buildSectionTitle(
                      context,
                      icon: Icons.attach_file_rounded,
                      title: 'complaintMediaLbl',
                    ),
                    SizedBox(height: 10.sp(context)),
                    _buildComplaintMediaCard(
                      context,
                      complaint,
                    ),
                  ],

                  if (_hasTechnicianProof(complaint)) ...[
                    SizedBox(height: 20.sp(context)),
                    _buildSectionTitle(
                      context,
                      icon: Icons.verified_outlined,
                      title: 'technicianProofLbl',
                    ),
                    SizedBox(height: 10.sp(context)),
                    _buildTechnicianProofCard(
                      context,
                      complaint,
                    ),
                  ],

                  if (complaint.completionNote.isNotEmpty) ...[
                    SizedBox(height: 20.sp(context)),
                    _buildSectionTitle(
                      context,
                      icon: Icons.task_alt_rounded,
                      title: 'completionNoteLbl',
                    ),
                    SizedBox(height: 10.sp(context)),
                    _buildCompletionNoteCard(
                      context,
                      complaint,
                    ),
                  ],

                  if (complaint.activityTimeline.isNotEmpty) ...[
                    SizedBox(height: 20.sp(context)),
                    _buildSectionTitle(
                      context,
                      icon: Icons.timeline_rounded,
                      title: 'activityTimelineLbl',
                    ),
                    SizedBox(height: 10.sp(context)),
                    _buildActivityTimelineCard(
                      context,
                      complaint,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        if (!userDetailsCubit.isSuperAdmin())
          _buildBottomAction(
            context,
            complaint,
          ),
      ],
    );
  }

  Widget _buildSectionTitle(
    BuildContext context, {
    required IconData icon,
    required String title,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 32.sp(context),
          height: 32.sp(context),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 17.sp(context),
            color: colorScheme.primary,
          ),
        ),
        SizedBox(width: 10.sp(context)),
        Text(
          context.tr(title),
          style: TextStyle(
            fontSize: 16.sp(context),
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    final locationName = [
      if (complaint.wardName.isNotEmpty) complaint.wardName,
      if (complaint.roomName.isNotEmpty) complaint.roomName,
    ].join(' • ');

    return _buildCard(
      context,
      child: Column(
        children: [
          _buildInfoRow(
            context,
            icon: Icons.person_outline_rounded,
            label: context.tr('addedByLbl'),
            value: complaint.addedBy,
          ),

          _buildCardDivider(context),

          _buildInfoRow(
            context,
            icon: Icons.apartment_rounded,
            label: context.tr('departmentLbl'),
            value: complaint.departmentName,
          ),

          if (locationName.isNotEmpty || complaint.bedName.isNotEmpty) ...[
            _buildCardDivider(context),
            _buildLocationInfo(
              context,
              location: locationName.isNotEmpty ? locationName : '-',
              bed: complaint.bedName.isNotEmpty ? complaint.bedName : '-',
            ),
          ],

          _buildCardDivider(context),

          _buildDescriptionRow(
            context,
            complaint.description,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.all(16.sp(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIconContainer(
            context,
            icon,
          ),
          SizedBox(width: 14.sp(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp(context),
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.sp(context)),
                ReadMoreWidget(
                  text: value.isEmpty ? '-' : value,
                  trimLine: 2,
                  fontsize: 15.sp(context),
                  fontColor: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionRow(
    BuildContext context,
    String description,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.all(16.sp(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIconContainer(
            context,
            Icons.description_outlined,
          ),
          SizedBox(width: 14.sp(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('problemDescriptionLbl'),
                  style: TextStyle(
                    fontSize: 12.sp(context),
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 5.sp(context)),
                ReadMoreWidget(
                  text: description.isEmpty ? '-' : description,
                  fontsize: 15.sp(context),
                  fontColor: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInfo(
    BuildContext context, {
    required String location,
    required String bed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.all(16.sp(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIconContainer(
            context,
            Icons.location_on_outlined,
          ),
          SizedBox(width: 14.sp(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildSmallInfo(
                        context,
                        label: context.tr('locationLbl'),
                        value: location,
                      ),
                    ),
                    SizedBox(width: 12.sp(context)),
                    Container(
                      width: 1,
                      height: 40.sp(context),
                      color: colorScheme.outlineVariant,
                    ),
                    SizedBox(width: 12.sp(context)),
                    Expanded(
                      child: _buildSmallInfo(
                        context,
                        label: context.tr('bedLbl'),
                        value: bed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallInfo(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.sp(context),
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.sp(context)),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.sp(context),
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildComplaintMediaCard(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return _buildCard(
      context,
      child: Padding(
        padding: EdgeInsets.all(12.sp(context)),
        child: AttachmentsWidget(
          images: complaint.images,
          videoUrl: complaint.video,
          audioUrl: complaint.audio,
        ),
      ),
    );
  }

  Widget _buildTechnicianProofCard(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return _buildCard(
      context,
      child: Padding(
        padding: EdgeInsets.all(12.sp(context)),
        child: AttachmentsWidget(
          technicianImages: complaint.technicianImages,
          videoUrl: complaint.technicianVideo,
        ),
      ),
    );
  }

  Widget _buildCompletionNoteCard(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return _buildCard(
      context,
      child: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIconContainer(
              context,
              Icons.task_alt_rounded,
            ),
            SizedBox(width: 14.sp(context)),
            Expanded(
              child: ReadMoreWidget(
                text: complaint.completionNote,
                trimLine: 4,
                fontsize: 15.sp(context),
                fontColor: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTimelineCard(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return _buildCard(
      context,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 14.sp(context),
          vertical: 16.sp(context),
        ),
        child: ActivityTimelineWidget(
          activityTimeline: complaint.activityTimeline,
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required Widget child,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildIconContainer(
    BuildContext context,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 42.sp(context),
      height: 42.sp(context),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: colorScheme.primary,
        size: 20.sp(context),
      ),
    );
  }

  Widget _buildCardDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16.sp(context),
      endIndent: 16.sp(context),
      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6),
    );
  }

  Widget _buildStatusBadge(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 11.sp(context),
        vertical: 6.sp(context),
      ),
      decoration: BoxDecoration(
        color: complaint.status.color,
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: complaint.status.color.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        context.tr(complaint.status.label),
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 11.sp(context),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.sp(context),
        vertical: 5.sp(context),
      ),
      decoration: BoxDecoration(
        color: complaint.priority.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_rounded,
            size: 13.sp(context),
            color: complaint.priority.color,
          ),
          SizedBox(width: 4.sp(context)),
          Flexible(
            child: Text(
              context.tr(complaint.priority.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: complaint.priority.color,
                fontSize: 11.sp(context),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    final isClosed = complaint.status == StatusType.closed;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16.sp(context),
        12.sp(context),
        16.sp(context),
        16.sp(context),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: isClosed ? _buildReopenButton(context, complaint) : _buildCloseButton(context, complaint),
      ),
    );
  }

  Widget _buildCloseButton(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return BlocConsumer<CloseComplaintsCubit, CloseComplaintsState>(
      listener: (context, state) {
        if (state is CloseComplaintsSuccess) {
          deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(
            complaintId: complaint.id,
            newStatus: StatusType.closed,
          );

          Navigator.pop(context);
        }

        if (state is CloseComplaintsFailure) {
          UiUtils.showCustomSnackBar(
            context: context,
            backgroundColor: Colors.red,
            errorMessage: state.errorMessage,
          );
        }
      },
      builder: (context, state) {
        return CustomButtonWidget(
          height: 48.sp(context),
          width: context.width,
          isLoading: state is CloseComplaintsProgress,
          onTap: () {
            context.read<CloseComplaintsCubit>().closeComplaints(
              complaintId: complaint.id,
            );
          },
          text: context.tr('closeLbl'),
        );
      },
    );
  }

  Widget _buildReopenButton(
    BuildContext context,
    ComplaintListModel complaint,
  ) {
    return BlocConsumer<ReopenComplaintsCubit, ReopenComplaintsState>(
      listener: (context, state) {
        if (state is ReopenComplaintsSuccess) {
          deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(
            complaintId: complaint.id,
            newStatus: StatusType.open,
          );

          Navigator.pop(context);
        }

        if (state is ReopenComplaintsFailure) {
          UiUtils.showCustomSnackBar(
            context: context,
            backgroundColor: Colors.red,
            errorMessage: state.errorMessage,
          );
        }
      },
      builder: (context, state) {
        return CustomButtonWidget(
          height: 48.sp(context),
          width: context.width,
          isLoading: state is ReopenComplaintsProgress,
          onTap: () {
            context.read<ReopenComplaintsCubit>().reopenComplaints(
              complaintId: complaint.id,
            );
          },
          text: context.tr('reopenLbl'),
        );
      },
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    String errorMessage,
  ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.sp(context)),
        child: CustomErrorWidget(
          errorMessage: errorMessage,
          onRetry: _fetchComplaint,
        ),
      ),
    );
  }

  bool _hasComplaintMedia(ComplaintListModel complaint) {
    return complaint.images.isNotEmpty || complaint.video.isNotEmpty || complaint.audio.isNotEmpty;
  }

  bool _hasTechnicianProof(ComplaintListModel complaint) {
    return complaint.technicianImages.isNotEmpty || complaint.technicianVideo.isNotEmpty;
  }
}
