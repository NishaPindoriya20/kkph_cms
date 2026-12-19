import 'package:complain_management/cubit/complaints_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/ward_model.dart';

import 'package:complain_management/screens/widgets/filter_bottomsheet.dart';
import 'package:complain_management/screens/widgets/task_card.dart';
import 'package:complain_management/utils/debouncer.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/custom_paginated_listview_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:complain_management/widgets/empty_list_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final GlobalKey<TaskScreenState> taskGlobalKey = GlobalKey<TaskScreenState>();

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => TaskScreenState();
  static Route<dynamic>? route(RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => const TaskScreen());
  }
}

class TaskScreenState extends State<TaskScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 1000);
  String _previousQuery = '';

  ValueNotifier<StatusType?> selectedStatusNotifier = ValueNotifier<StatusType?>(null);
  String? selectedDate;
  int selectedWardId = 0;
  List<int> selectedRoomIds = [];
  String selectedWardName = '';
  List<String> selectedRoomNames = [];
  WardModel? selectedWard;
  final ValueNotifier<bool> isFilterAppliedNotifier = ValueNotifier(false);
  final ScrollController _filterScrollController = ScrollController();
  final Map<StatusType?, GlobalKey> _filterKeys = {
    null: GlobalKey(),
    ...{for (final status in StatusType.values) status: GlobalKey()},
  };

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _updateFilterState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GetComplaintsCubit>().getComplaints(status: selectedStatusNotifier.value?.apiName ?? '', date: selectedDate ?? '', wardId: selectedWardId, roomIds: selectedRoomIds);
    });
  }

  void _updateFilterState() {
    isFilterAppliedNotifier.value = selectedDate != null || selectedWardId != 0 || selectedRoomIds.isNotEmpty;
  }

  Future<void> openStatusFilter(StatusType? status) async {
    selectedStatusNotifier.value = status;
    _scrollToSelectedFilter(status);
    await _fetchComplaints();
  }

  Future<void> _fetchComplaints() {
    return context.read<GetComplaintsCubit>().getComplaints(
      status: selectedStatusNotifier.value?.apiName ?? '',
      date: selectedDate ?? '',
      wardId: selectedWardId,
      roomIds: selectedRoomIds,
      searchQuery: _searchController.text.trim(),
    );
  }

  void updateTaskStatusLocally({
    required int complaintId,
    required StatusType newStatus,
    String holdReason = '',
    String completionNote = '',
    List<TechnicianImageModel> proofImages = const [],
    String videoUrl = '',
  }) {
    context.read<GetComplaintsCubit>().updateTaskLocally(
      complaintId: complaintId,
      newStatus: newStatus,
      currentFilterStatus: selectedStatusNotifier.value?.apiName ?? '',
      holdReason: holdReason,
      completionNote: completionNote,
      proofImages: proofImages,
      videoUrl: videoUrl,
    );
  }

  Future<void> pendingFilter() async {
    await context.read<GetComplaintsCubit>().getComplaints(status: StatusType.assigned.apiName);
  }

  void _scrollToSelectedFilter(StatusType? status) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filterKey = _filterKeys[status];

      if (filterKey?.currentContext != null) {
        Scrollable.ensureVisible(
          filterKey!.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: 0.5,
        );
      }
    });
  }

  Future<void> openFilterBottomSheet() async {
    final complaintsCubit = context.read<GetComplaintsCubit>();

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: complaintsCubit),
          ],
          child: FilterBottomSheet(
            selectedDate: selectedDate,
            selectedWardId: selectedWardId,
            selectedRoomIds: selectedRoomIds,
            selectedWardName: selectedWardName,
            selectedRoomNames: selectedRoomNames,
            selectedWard: selectedWard,
          ),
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
    complaintsCubit.getComplaints(
      status: selectedStatusNotifier.value?.apiName ?? '',
      date: date ?? '',
      wardId: wardId,
      roomIds: roomIds,
    );
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    _filterScrollController.dispose();
    isFilterAppliedNotifier.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final currentQuery = _searchController.text.trim();

    if (currentQuery != _previousQuery) {
      _previousQuery = currentQuery;

      _debouncer.run(() {
        context.read<GetComplaintsCubit>().getComplaints(
          status: selectedStatusNotifier.value?.apiName ?? '',
          date: selectedDate ?? '',
          wardId: selectedWardId,
          roomIds: selectedRoomIds,
          searchQuery: currentQuery,
        );
      });
    }
  }

  Future<void> _onRefresh() async {
    _searchController
      ..removeListener(_onSearchChanged)
      ..clear();
    _previousQuery = '';
    _searchController.addListener(_onSearchChanged);

    setState(() {
      selectedDate = null;
      selectedWardId = 0;
      selectedRoomIds = [];
      selectedWardName = '';
      selectedRoomNames = [];
      selectedWard = null;
    });

    _updateFilterState();

    await context.read<GetComplaintsCubit>().getComplaints(
      status: selectedStatusNotifier.value?.apiName ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.sp(context)),
      child: Column(
        spacing: 16.sp(context),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCustomTabList(),
          _buildSearchBarWidget(context),
          _buildTabView(),
        ],
      ),
    );
  }

  Widget _buildTabView() {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<GetComplaintsCubit, GetComplaintsState>(
          builder: (context, state) {
            if (state is GetComplaintsFetchProgress) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is GetComplaintsFetchFailure) {
              return CustomErrorWidget(
                errorMessage: state.errorMessage,
                onRetry: () {
                  context.read<GetComplaintsCubit>().getComplaints(date: selectedDate ?? '', wardId: selectedWardId, roomIds: selectedRoomIds);
                },
              );
            }

            if (state is GetComplaintsFetchSuccess) {
              if (state.complaints.isEmpty) {
                return const EmptyListwidget(emptyMsg: 'noComplaintsFoundLbl', fontsize: 20);
              }
              return PaginatedBlocListView<ComplaintListModel>(
                physics: const AlwaysScrollableScrollPhysics(),
                items: state.complaints,
                hasMore: context.read<GetComplaintsCubit>().hasMore(),
                isLoading: state.isLoading,
                isInitialLoad: false,
                onLoadMore: context.read<GetComplaintsCubit>().loadMoreComplaints,
                itemBuilder: (context, item, index) {
                  return TaskCard(
                    key: ValueKey(item.id),
                    complaint: item,
                    showStatusChip: selectedStatusNotifier.value == null,
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildCustomTabList() {
    return BlocBuilder<UserDetailsCubit, UserDetailsState>(
      builder: (context, state) {
        final isSuperAdmin = state is UserDetailsFetchSuccess && state.userDetail.isSuperAdmin;
        final visibleStatuses = StatusType.values.where((status) {
          if (status == StatusType.open) {
            return isSuperAdmin;
          }
          return true;
        }).toList();
        return SingleChildScrollView(
          controller: _filterScrollController,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterTab(null),
              ...visibleStatuses.map(_buildFilterTab),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTab(StatusType? status) {
    final theme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: selectedStatusNotifier,
      builder: (context, selectedStatus, child) {
        final isActive = selectedStatus == status;

        return Container(
          key: _filterKeys[status],
          child: GestureDetector(
            onTap: () {
              selectedStatusNotifier.value = status;
              _fetchComplaints();
              _scrollToSelectedFilter(status);
            },
            child: Container(
              margin: EdgeInsets.only(right: 8.sp(context)),
              padding: EdgeInsets.symmetric(horizontal: 20.sp(context), vertical: 8.sp(context)),
              decoration: BoxDecoration(
                color: isActive ? theme.primaryColor : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12.sp(context)),
                border: Border.all(color: theme.colorScheme.outline),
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
          ),
        );
      },
    );
  }

  Widget _buildSearchBarWidget(BuildContext context) {
    return CustomTextField(
      controller: _searchController,

      hintText: context.tr('searchLbl'),
      prefixIcon: Icon(Icons.search, size: 20.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
      textColor: Theme.of(context).colorScheme.onSurface,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: EdgeInsets.all(context.sp(8)),
      borderType: CustomTextFormFieldBorder.outline,
      borderColor: Theme.of(context).colorScheme.outline,
    );
  }
}

// import 'package:complain_management/cubit/complaints_cubit.dart';
// import 'package:complain_management/localization/localization_extension.dart';

// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/model/ward_model.dart';
// import 'package:complain_management/routes/routes.dart';
// import 'package:complain_management/screens/widgets/filter_bottomsheet.dart';

// import 'package:complain_management/screens/widgets/task_card.dart';
// import 'package:complain_management/utils/debouncer.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/utils/uiutils.dart';
// import 'package:complain_management/widgets/custom_error_widget.dart';
// import 'package:complain_management/widgets/custom_paginated_listview_widget.dart';
// import 'package:complain_management/widgets/custom_textfield.dart';
// import 'package:complain_management/widgets/empty_list_widget.dart';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// final GlobalKey<TaskScreenState> taskGlobalKey = GlobalKey<TaskScreenState>();

// enum ComplaintFilter { all, pending, inProgress, onHold, completed, closed }

// class TaskScreen extends StatefulWidget {
//   const TaskScreen({super.key, this.selectedFilter = ComplaintFilter.all});
//   final ComplaintFilter selectedFilter;

//   @override
//   State<TaskScreen> createState() => TaskScreenState();
//   static Route<dynamic>? route(RouteSettings settings) {
//     final args = settings.arguments! as Map<String, dynamic>;
//     return MaterialPageRoute(
//       builder: (_) => TaskScreen(
//         selectedFilter: args['selectedFilter'] as ComplaintFilter,
//       ),
//     );
//   }
// }

// class TaskScreenState extends State<TaskScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   final Debouncer _debouncer = Debouncer(milliseconds: 1000);
//   String _previousQuery = '';
//   ComplaintFilter selectedFilter = ComplaintFilter.all;

//   String? selectedDate;
//   int selectedWardId = 0;
//   List<int> selectedRoomIds = [];
//   String selectedWardName = '';
//   List<String> selectedRoomNames = [];
//   WardModel? selectedWard;
//   final ValueNotifier<bool> isFilterAppliedNotifier = ValueNotifier(false);

//   final ScrollController _filterScrollController = ScrollController();

//   final ValueNotifier<bool> isTabChanging = ValueNotifier(false);
//   final Map<ComplaintFilter, GlobalKey> _filterKeys = {
//     ComplaintFilter.all: GlobalKey(),
//     ComplaintFilter.pending: GlobalKey(),
//     ComplaintFilter.inProgress: GlobalKey(),
//     ComplaintFilter.onHold: GlobalKey(),
//     ComplaintFilter.completed: GlobalKey(),
//     ComplaintFilter.closed: GlobalKey(),
//   };
//   @override
//   void initState() {
//     super.initState();
//     _searchController.addListener(_onSearchChanged);
//     _updateFilterState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<GetComplaintsCubit>().getComplaints(status: _getStatusFilter(), date: selectedDate ?? '', wardId: selectedWardId, roomIds: selectedRoomIds);
//     });
//   }

//   void _updateFilterState() {
//     isFilterAppliedNotifier.value = selectedDate != null || selectedWardId != 0 || selectedRoomIds.isNotEmpty;
//   }

//   void updateTaskStatusLocally({
//     required int complaintId,
//     required StatusType newStatus,
//     String holdReason = '',
//     String completionNote = '',
//     List<TechnicianImageModel> proofImages = const [],
//     String videoUrl = '',
//   }) {
//     context.read<GetComplaintsCubit>().updateTaskLocally(
//       complaintId: complaintId,
//       newStatus: newStatus,
//       currentFilterStatus: _getStatusFilter(),
//       holdReason: holdReason,
//       completionNote: completionNote,
//       proofImages: proofImages,
//       videoUrl: videoUrl,
//     );
//   }

//   Future<void> pendingFilter() async {
//     await context.read<GetComplaintsCubit>().getComplaints(
//       status: StatusType.assigned.apiName,
//     );
//   }

//   void openFilter(ComplaintFilter filter) {
//     if (!mounted) return;

//     setState(() {
//       selectedFilter = filter;
//     });
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _scrollToSelectedFilter(filter);
//     });
//     context.read<GetComplaintsCubit>().getComplaints(
//       status: _getStatusFilter(),
//       date: selectedDate ?? '',
//       wardId: selectedWardId,
//       roomIds: selectedRoomIds,
//       searchQuery: _searchController.text.trim(),
//     );
//   }

//   String _getStatusFilter() {
//     switch (selectedFilter) {
//       case ComplaintFilter.pending:
//         return StatusType.assigned.apiName;
//       case ComplaintFilter.inProgress:
//         return StatusType.inProgress.apiName;
//       case ComplaintFilter.onHold:
//         return StatusType.onHold.apiName;
//       case ComplaintFilter.completed:
//         return StatusType.completed.apiName;
//       case ComplaintFilter.closed:
//         return StatusType.closed.apiName;
//       case ComplaintFilter.all:
//       default:
//         return '';
//     }
//   }

//   String _filterLabel(ComplaintFilter filter) {
//     switch (filter) {
//       case ComplaintFilter.all:
//         return context.tr('allLbl');
//       case ComplaintFilter.pending:
//         return context.tr('pendingLbl');
//       case ComplaintFilter.inProgress:
//         return context.tr('inProgressLbl');
//       case ComplaintFilter.onHold:
//         return context.tr('onHoldLbl');
//       case ComplaintFilter.completed:
//         return context.tr('completedLbl');
//       case ComplaintFilter.closed:
//         return context.tr('closedLbl');
//     }
//   }

//   Future<void> _onFilterChanged(ComplaintFilter filter) async {
//     if (isTabChanging.value) {
//       UiUtils.showCustomSnackBar(context: context, errorMessage: context.trRead('pleaseWaitUntilPreviousRequestInProgressLbl'));

//       return;
//     }

//     isTabChanging.value = true;
//     setState(() {
//       selectedFilter = filter;
//     });
//     _scrollToSelectedFilter(filter);
//     try {
//       await context.read<GetComplaintsCubit>().getComplaints(
//         status: _getStatusFilter(),
//         date: selectedDate ?? '',
//         wardId: selectedWardId,
//         roomIds: selectedRoomIds,
//         searchQuery: _searchController.text.trim(),
//       );
//     } finally {
//       isTabChanging.value = false;
//     }
//   }

//   void _scrollToSelectedFilter(ComplaintFilter filter) {
//     final filterKey = _filterKeys[filter];

//     if (filterKey?.currentContext != null) {
//       Scrollable.ensureVisible(
//         filterKey!.currentContext!,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }

//   Future<void> openFilterBottomSheet() async {
//     final complaintsCubit = context.read<GetComplaintsCubit>();

//     final result = await showModalBottomSheet<Map<String, dynamic>>(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return MultiBlocProvider(
//           providers: [
//             BlocProvider.value(value: complaintsCubit),
//           ],
//           child: FilterBottomSheet(
//             selectedDate: selectedDate,
//             selectedWardId: selectedWardId,
//             selectedRoomIds: selectedRoomIds,
//             selectedWardName: selectedWardName,
//             selectedRoomNames: selectedRoomNames,
//             selectedWard: selectedWard,
//           ),
//         );
//       },
//     );

//     if (result == null) return;

//     final date = result['date'] as String?;
//     final wardId = result['wardId'] as int? ?? 0;
//     final roomIds = List<int>.from(result['roomIds'] as List<int>? ?? []);
//     setState(() {
//       selectedDate = date;
//       selectedWardId = wardId;
//       selectedRoomIds = roomIds;
//       selectedWardName = result['wardName'] as String? ?? '';
//       selectedRoomNames = List<String>.from(result['roomNames'] as List<String>? ?? []);
//       selectedWard = result['ward'] as WardModel?;
//     });
//     _updateFilterState();
//     complaintsCubit.getComplaints(
//       status: _getStatusFilter(),
//       date: date ?? '',
//       wardId: wardId,
//       roomIds: roomIds,
//     );
//   }

//   @override
//   void dispose() {
//     _searchController
//       ..removeListener(_onSearchChanged)
//       ..dispose();

//     _filterScrollController.dispose();
//     isTabChanging.dispose();
//     isFilterAppliedNotifier.dispose();
//     _debouncer.dispose();
//     super.dispose();
//   }

//   void _onSearchChanged() {
//     final currentQuery = _searchController.text.trim();

//     if (currentQuery != _previousQuery) {
//       _previousQuery = currentQuery;

//       _debouncer.run(() {
//         context.read<GetComplaintsCubit>().getComplaints(
//           status: _getStatusFilter(),
//           date: selectedDate ?? '',
//           wardId: selectedWardId,
//           roomIds: selectedRoomIds,

//           searchQuery: currentQuery,
//         );
//       });
//     }
//   }

//   Future<void> _onRefresh() async {
//     _searchController
//       ..removeListener(_onSearchChanged)
//       ..clear();

//     _previousQuery = '';
//     _searchController.addListener(_onSearchChanged);

//     setState(() {
//       selectedDate = null;
//       selectedWardId = 0;
//       selectedRoomIds = [];
//       selectedWardName = '';
//       selectedRoomNames = [];
//       selectedWard = null;
//     });

//     _updateFilterState();

//     await context.read<GetComplaintsCubit>().getComplaints(
//       status: _getStatusFilter(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.all(16.sp(context)),
//       child: Column(
//         spacing: 16.sp(context),
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildCustomTabList(),
//           _buildSearchBarWidget(context),

//           _buildTabView(),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabView() {
//     return Expanded(
//       child: RefreshIndicator(
//         // onRefresh: () async {
//         //   setState(() {
//         //     selectedDate = null;
//         //     selectedWardId = 0;
//         //     selectedRoomIds = [];
//         //     selectedWardName = '';
//         //     selectedRoomNames = [];
//         //     selectedWard = null;
//         //   });

//         //   _updateFilterState();

//         //   await context.read<GetComplaintsCubit>().getComplaints(
//         //     status: _getStatusFilter(),
//         //   );
//         // },
//         onRefresh: _onRefresh,
//         child: BlocBuilder<GetComplaintsCubit, GetComplaintsState>(
//           builder: (context, state) {
//             if (state is GetComplaintsFetchProgress) {
//               return const Center(
//                 child: CircularProgressIndicator(),
//               );
//             }

//             if (state is GetComplaintsFetchFailure) {
//               return CustomErrorWidget(
//                 errorMessage: state.errorMessage,
//                 onRetry: () {
//                   context.read<GetComplaintsCubit>().getComplaints(
//                     status: _getStatusFilter(),
//                     date: selectedDate ?? '',
//                     wardId: selectedWardId,
//                     roomIds: selectedRoomIds,
//                   );
//                 },
//               );
//             }

//             if (state is GetComplaintsFetchSuccess) {
//               if (state.complaints.isEmpty) {
//                 return const EmptyListwidget(
//                   emptyMsg: 'noComplaintsFoundLbl',
//                   fontsize: 20,
//                 );
//               }
//               return PaginatedBlocListView<ComplaintListModel>(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 items: state.complaints,
//                 hasMore: context.read<GetComplaintsCubit>().hasMore(),
//                 isLoading: state.isLoading,
//                 isInitialLoad: false,
//                 onLoadMore: context.read<GetComplaintsCubit>().loadMoreComplaints,
//                 itemBuilder: (context, item, index) {
//                   final location = [
//                     if (item.wardName.trim().isNotEmpty) item.wardName.trim(),
//                     if (item.roomName.trim().isNotEmpty) '${context.tr('roomLbl')}: ${item.roomName.trim()}',
//                     if (item.bedName.trim().isNotEmpty) '${context.tr('bedLbl')}: ${item.bedName.trim()}',
//                   ].join(' / ');
//                   return TaskCard(
//                     key: ValueKey(item.id),
//                     complaintId: item.id,
//                     date: item.createdAt,
//                     title: item.description,
//                     holdReason: item.holdReason,
//                     location: location,
//                     priority: item.priority,
//                     currentStatus: item.status,
//                     assignedTo: item.assignedTo,
//                     images: item.images,
//                     videoUrl: item.video,
//                     audioUrl: item.audio,
//                     showStatusChip: selectedFilter == ComplaintFilter.all,
//                     onViewSubmittedDetails: () {
//                       final args = {
//                         'completionNote': item.completionNote,
//                         'completionVideoUrl': item.technicianVideo,
//                         'proofImages': item.technicianImages,
//                         'date': item.createdAt,
//                         'location': '${item.wardName} / ${item.roomName}',
//                         'problemDescription': item.description,
//                       };

//                       Navigator.pushNamed(
//                         context,
//                         Routes.completionDetailsScreen,
//                         arguments: args,
//                       );
//                     },
//                     onViewDetails: () {
//                       Navigator.pushNamed(
//                         context,
//                         Routes.taskDetailsScreen,
//                         arguments: {
//                           'complaint': item,
//                         },
//                       );
//                     },
//                     // onViewDetails: () {
//                     //   final args = {
//                     //     'complaintantName': item.complainantName,
//                     //     'complaintantPhone': item.complainantPhone,
//                     //     'complaintDescription': item.description,
//                     //     'departmentName': item.departmentName,
//                     //     'audioUrl': item.audio,
//                     //     'videoUrl': item.video,
//                     //     'images': item.images,
//                     //   };

//                     //   Navigator.pushNamed(
//                     //     context,
//                     //     Routes.taskDetailsScreen,
//                     //     arguments: args,
//                     //   );
//                     // },
//                   );
//                 },
//               );
//             }

//             return const SizedBox();
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildCustomTabList() {
//     return SingleChildScrollView(
//       controller: _filterScrollController,
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: [
//           _buildFilterTab(ComplaintFilter.all),
//           _buildFilterTab(ComplaintFilter.pending),
//           _buildFilterTab(ComplaintFilter.inProgress),
//           _buildFilterTab(ComplaintFilter.onHold),
//           _buildFilterTab(ComplaintFilter.completed),
//           _buildFilterTab(ComplaintFilter.closed),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilterTab(ComplaintFilter filter) {
//     final theme = Theme.of(context);
//     final isActive = selectedFilter == filter;

//     return GestureDetector(
//       key: _filterKeys[filter],
//       onTap: () => _onFilterChanged(filter),
//       child: Container(
//         margin: EdgeInsets.only(right: 8.sp(context)),
//         padding: EdgeInsets.symmetric(horizontal: 20.sp(context), vertical: 8.sp(context)),
//         decoration: BoxDecoration(
//           color: isActive ? theme.primaryColor : theme.colorScheme.surface,
//           borderRadius: BorderRadius.circular(12.sp(context)),
//           border: Border.all(color: theme.colorScheme.outline),
//         ),
//         child: Text(
//           _filterLabel(filter),
//           style: TextStyle(
//             color: isActive ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
//             fontWeight: FontWeight.w600,
//             fontSize: 14.sp(context),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSearchBarWidget(BuildContext context) {
//     return CustomTextField(
//       controller: _searchController,

//       hintText: context.tr('searchLbl'),
//       prefixIcon: Icon(Icons.search, size: 20.sp(context), color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
//       textColor: Theme.of(context).colorScheme.onSurface,
//       fillColor: Theme.of(context).colorScheme.surface,
//       contentPadding: EdgeInsets.all(context.sp(8)),
//       borderType: CustomTextFormFieldBorder.outline,
//       borderColor: Theme.of(context).colorScheme.outline,
//     );
//   }
// }
