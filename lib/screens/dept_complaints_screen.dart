import 'package:complain_management/cubit/get_department_complaints_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/ward_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/screens/widgets/filter_bottomsheet.dart';
import 'package:complain_management/screens/widgets/task_card.dart';
import 'package:complain_management/utils/debouncer.dart';
import 'package:complain_management/utils/notification_services.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/custom_paginated_listview_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:complain_management/widgets/empty_list_widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final GlobalKey<DeptComplaintsScreenState> deptComplaintsGlobalKey = GlobalKey<DeptComplaintsScreenState>();

class DeptComplaintsScreen extends StatefulWidget {
  const DeptComplaintsScreen({super.key});

  @override
  State<DeptComplaintsScreen> createState() => DeptComplaintsScreenState();

  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(builder: (_) => const DeptComplaintsScreen());
  }
}

class DeptComplaintsScreenState extends State<DeptComplaintsScreen> {
  ValueNotifier<StatusType?> selectedStatusNotifier = ValueNotifier<StatusType?>(null);
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 1000);
  String _previousQuery = '';
  String? selectedDate;
  int selectedWardId = 0;
  List<int> selectedRoomIds = [];
  String selectedWardName = '';
  List<String> selectedRoomNames = [];
  WardModel? selectedWard;
  final ValueNotifier<bool> isFilterAppliedNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    _updateFilterState();
    _fetchComplaints();
  }

  Future<void> _fetchComplaints() async {
    return context.read<GetDepartmentComplaintsCubit>().getDepartmentComplaints(
      status: selectedStatusNotifier.value?.apiName ?? '',
      date: selectedDate ?? '',
      wardId: selectedWardId,
      roomIds: selectedRoomIds,
      searchQuery: _searchController.text.trim(),
    );
  }

  void _onSearchChanged() {
    final currentQuery = _searchController.text.trim();

    if (currentQuery != _previousQuery) {
      _previousQuery = currentQuery;

      _debouncer.run(_fetchComplaints);
    }
  }

  void _updateFilterState() {
    isFilterAppliedNotifier.value = selectedDate != null || selectedWardId != 0 || selectedRoomIds.isNotEmpty;
  }

  Future<void> openFilterBottomSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FilterBottomSheet(
          selectedDate: selectedDate,
          selectedWardId: selectedWardId,
          selectedRoomIds: selectedRoomIds,
          selectedWardName: selectedWardName,
          selectedRoomNames: selectedRoomNames,
          selectedWard: selectedWard,
        );
      },
    );

    if (result == null) return;

    final date = result['date'] as String?;
    final wardId = result['wardId'] as int? ?? 0;
    final roomIds = List<int>.from(result['roomIds'] as List<int>? ?? []);
    setState(() {
      selectedDate = date;
      selectedWardId = wardId;
      selectedRoomIds = roomIds;
      selectedWardName = result['wardName'] as String? ?? '';
      selectedRoomNames = List<String>.from(result['roomNames'] as List<String>? ?? []);
      selectedWard = result['ward'] as WardModel?;
    });
    _updateFilterState();
    _fetchComplaints();
  }

  Future<void> _handleAddComplaint() async {
    final currentStatus = await NotificationService.getNotificationPermission();

    if (NotificationService.isNotificationPermissionGranted(
      currentStatus,
    )) {
      _navigateToComplaintForm();
      return;
    }

    final requestedStatus = await NotificationService.requestNotificationPermission();

    if (NotificationService.isNotificationPermissionGranted(
      requestedStatus,
    )) {
      _navigateToComplaintForm();
      return;
    }

    await NotificationService.openNotificationSettings();
  }

  void _navigateToComplaintForm() {
    if (!mounted) return;

    Navigator.pushNamed(
      context,
      Routes.complaintsFormScreen,
    );
  }

  void addDepartmentComplaintLocally({required ComplaintListModel complaint}) {
    context.read<GetDepartmentComplaintsCubit>().addDepartmentComplaintLocally(complaint: complaint);
  }

  void changeComplaintsStatusLocally({required int complaintId, required StatusType newStatus}) {
    context.read<GetDepartmentComplaintsCubit>().changeComplaintsStatusLocally(complaintId: complaintId, newStatus: newStatus);
  }

  void _clearFilters() {
    selectedDate = null;
    selectedWardId = 0;
    selectedRoomIds = [];
    selectedWardName = '';
    selectedRoomNames = [];
    selectedWard = null;
  }

  Future<void> _onRefresh() async {
    _previousQuery = '';
    _searchController.clear();
    setState(_clearFilters);

    _updateFilterState();

    await context.read<GetDepartmentComplaintsCubit>().getDepartmentComplaints(
      status: selectedStatusNotifier.value?.apiName ?? '',
    );
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    selectedStatusNotifier.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilterTabBar(),
        _buildSearchBarWidget(context),
        _buildTabView(context),
      ],
    );
  }

  Widget _buildTabView(BuildContext context) {
    return Expanded(
      child: Stack(
        children: [
          ValueListenableBuilder(
            valueListenable: selectedStatusNotifier,
            builder: (context, selectedStatus, child) {
              return BlocBuilder<GetDepartmentComplaintsCubit, GetDepartmentComplaintsState>(
                builder: (context, state) {
                  if (state is GetDepartmentComplaintsFetchProgress) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is GetDepartmentComplaintsFetchFailure) {
                    return CustomErrorWidget(errorMessage: state.errorMessage, onRetry: _fetchComplaints);
                  }
                  if (state is GetDepartmentComplaintsFetchSuccess) {
                    final complaints = selectedStatus == null ? state.departmentComplaints : state.departmentComplaints.where((complaint) => complaint.status == selectedStatus).toList();

                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: PaginatedBlocListView<ComplaintListModel>(
                        padding: EdgeInsets.all(16.sp(context)).copyWith(bottom: 35.sp(context)),
                        physics: const AlwaysScrollableScrollPhysics(),
                        items: complaints,
                        emptyWidget: EmptyListwidget(emptyMsg: context.tr('noComplaintsLbl')),
                        hasMore: context.read<GetDepartmentComplaintsCubit>().hasMore(),
                        isLoading: state.isLoading,
                        isInitialLoad: false,
                        onLoadMore: context.read<GetDepartmentComplaintsCubit>().loadMoreDepartmentComplaints,
                        itemBuilder: (context, item, index) {
                          return TaskCard(
                            complaint: item,
                            showStatusChip: selectedStatusNotifier.value == null,
                            showAssignee: true,
                            isdeptComplaints: true,
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox();
                },
              );
            },
          ),

          if (context.read<UserDetailsCubit>().isSuperAdmin()) const SizedBox() else _buildAddComplaintsButton(context),
        ],
      ),
    );
  }

  Widget _buildFilterTabBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(top: 16.sp(context)),
      child: Row(
        children: [
          _buildFilterTab(null),
          ...StatusType.values.map(_buildFilterTab),
        ],
      ),
    );
  }

  Widget _buildFilterTab(StatusType? status) {
    final theme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: selectedStatusNotifier,
      builder: (context, selectedStatus, child) {
        final isActive = selectedStatus == status;
        return GestureDetector(
          onTap: () {
            selectedStatusNotifier.value = status;
            _fetchComplaints();
          },
          child: Container(
            margin: EdgeInsets.only(right: 8.sp(context)),
            padding: EdgeInsets.symmetric(
              horizontal: 20.sp(context),
              vertical: 8.sp(context),
            ),
            decoration: BoxDecoration(
              color: isActive ? theme.colorScheme.primary : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12.sp(context)),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              status == null ? context.tr('allLbl') : context.tr(status.label),
              style: TextStyle(
                color: isActive ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddComplaintsButton(BuildContext context) {
    return GestureDetector(
      onTap: _handleAddComplaint,
      child: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: EdgeInsets.only(bottom: 12.sp(context), right: 12.sp(context)),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.sp(context), vertical: 8.sp(context)),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(8.sp(context))),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 16.sp(context), color: Theme.of(context).colorScheme.onPrimary),
                SizedBox(width: 4.sp(context)),
                Text(
                  context.tr('addComplaintLbl'),
                  style: TextStyle(fontSize: 12.sp(context), color: Theme.of(context).colorScheme.onPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBarWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(top: 16.sp(context)),
      child: CustomTextField(
        controller: _searchController,

        hintText: context.tr('searchLbl'),
        prefixIcon: Icon(Icons.search, size: 20.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
        textColor: Theme.of(context).colorScheme.onSurface,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: EdgeInsets.all(context.sp(8)),
        borderType: CustomTextFormFieldBorder.outline,
        borderColor: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
