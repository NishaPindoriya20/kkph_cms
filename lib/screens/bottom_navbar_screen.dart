import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/cubit/analytics_cubit.dart';
import 'package:complain_management/cubit/complaints_cubit.dart';
import 'package:complain_management/cubit/get_department_complaints_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';

import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/screens/dept_complaints_screen.dart';
import 'package:complain_management/screens/home_page.dart';
import 'package:complain_management/screens/profile_page.dart';
import 'package:complain_management/screens/task_screen.dart';
import 'package:complain_management/screens/widgets/dashboard_shimmer_widget.dart';
import 'package:complain_management/utils/notification_services.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/bottombar_item_widget.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final GlobalKey<BottomNavScreenState> dashboardKey = GlobalKey<BottomNavScreenState>();

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => BottomNavScreenState();
  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(
      builder: (_) => BottomNavScreen(key: dashboardKey),
    );
  }
}

class BottomNavScreenState extends State<BottomNavScreen> with SingleTickerProviderStateMixin {
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);
  late AnimationController _animationController;
  late final List<BottomTab> _tabs = [];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    context.read<UserDetailsCubit>().fetchUserDetails();

    NotificationService.handlePendingNotification();
  }

  void changeTab(int index) {
    _currentIndexNotifier.value = index;
    _animationController.forward(from: 0);
  }

  String _getAppBarTitle(BuildContext context, int index) {
    return context.tr(_tabs[index].item.title);
  }

  void _openBottomFilter() {
    if (taskGlobalKey.currentState != null) {
      taskGlobalKey.currentState?.openFilterBottomSheet();
    }
  }

  void _openDeptComplaintsFilter() {
    if (deptComplaintsGlobalKey.currentState != null) {
      deptComplaintsGlobalKey.currentState?.openFilterBottomSheet();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _currentIndexNotifier,
      builder: (context, currentIndex, child) {
        final taskIndex = _tabs.indexWhere((tab) => tab.type == BottomTabType.tasks);

        final complaintsIndex = _tabs.indexWhere((tab) => tab.type == BottomTabType.departmentComplaints);
        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            _currentIndexNotifier.value = 0;
          },
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Theme.of(context).colorScheme.primary,
              centerTitle: true,
              title: BlocBuilder<UserDetailsCubit, UserDetailsState>(
                builder: (context, state) {
                  return Text(
                    (state is UserDetailsFetchSuccess) ? _getAppBarTitle(context, currentIndex) : '',
                    style: TextStyle(fontSize: context.sp(18), color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold),
                  );
                },
              ),
              actions: currentIndex == taskIndex && taskIndex != -1
                  ? [
                      ValueListenableBuilder<bool>(
                        valueListenable: taskGlobalKey.currentState?.isFilterAppliedNotifier ?? ValueNotifier<bool>(false),
                        builder: (context, hasFilter, child) {
                          return Padding(
                            padding: EdgeInsets.only(right: 16.sp(context)),
                            child: GestureDetector(
                              onTap: _openBottomFilter,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(Icons.tune_rounded, color: Theme.of(context).colorScheme.onPrimary),

                                  if (hasFilter)
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        width: 10.sp(context),
                                        height: 10.sp(context),
                                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ]
                  : currentIndex == complaintsIndex && complaintsIndex != -1
                  ? [
                      ValueListenableBuilder<bool>(
                        valueListenable: deptComplaintsGlobalKey.currentState?.isFilterAppliedNotifier ?? ValueNotifier<bool>(false),
                        builder: (context, hasFilter, child) {
                          return Padding(
                            padding: EdgeInsets.only(right: 16.sp(context)),
                            child: GestureDetector(
                              onTap: _openDeptComplaintsFilter,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(Icons.tune_rounded, color: Theme.of(context).colorScheme.onPrimary),

                                  if (hasFilter)
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        width: 10.sp(context),
                                        height: 10.sp(context),
                                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ]
                  : [],
            ),
            body: BlocConsumer<UserDetailsCubit, UserDetailsState>(
              listener: (context, state) {
                if (state is UserDetailsFetchSuccess) {
                  final isTechnician = state.userDetail.isTechnician;
                  final canComplain = state.userDetail.canComplain;
                  final isSuperAdmin = state.userDetail.isSuperAdmin;
                  if (isTechnician || isSuperAdmin) {
                    _tabs
                      ..add(
                        BottomTab(
                          type: BottomTabType.home,
                          item: BottomNavItem(
                            title: 'homeLbl',
                            activeImageUrl: AppImages.homeActiveImage,
                            disableImageUrl: AppImages.homeInactiveImage,
                          ),
                          screen: MultiBlocProvider(
                            providers: [BlocProvider(create: (_) => AnalyticsCubit())],
                            child: HomeScreen(key: homeGlobalKey),
                          ),
                        ),
                      )
                      ..add(
                        BottomTab(
                          type: BottomTabType.tasks,
                          item: BottomNavItem(
                            title: isSuperAdmin ? 'complaintsLbl' : 'taskLbl',
                            activeImageUrl: AppImages.taskActiveImage,
                            disableImageUrl: AppImages.taskInactiveImage,
                          ),
                          screen: BlocProvider(
                            create: (_) => GetComplaintsCubit(),
                            child: TaskScreen(
                              key: taskGlobalKey,
                              //selectedFilter: NotificationService.comeFromNotification ? ComplaintFilter.pending : ComplaintFilter.all,
                            ),
                          ),
                        ),
                      );
                  }

                  if (canComplain || isSuperAdmin) {
                    _tabs.add(
                      BottomTab(
                        type: BottomTabType.departmentComplaints,
                        item: BottomNavItem(
                          title: isSuperAdmin ? 'dept.complaintsLbl' : 'complaintsLbl',

                          activeImageUrl: AppImages.complaintsActiveImage,
                          disableImageUrl: AppImages.complaintsInactiveImage,
                        ),
                        screen: BlocProvider(
                          create: (context) => GetDepartmentComplaintsCubit(),
                          child: DeptComplaintsScreen(
                            key: deptComplaintsGlobalKey,
                          ),
                        ),
                      ),
                    );
                  }

                  _tabs.add(
                    BottomTab(
                      type: BottomTabType.profile,
                      item: BottomNavItem(
                        title: 'profileLbl',
                        activeImageUrl: AppImages.profileActiveImage,
                        disableImageUrl: AppImages.profileInactiveImage,
                      ),
                      screen: const ProfileScreen(),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is UserDetailsFetchSuccess) {
                  final isTechnician = state.userDetail.isTechnician;
                  final canComplain = state.userDetail.canComplain;
                  final isSuperAdmin = state.userDetail.isSuperAdmin;
                  return IndexedStack(
                    index: currentIndex,
                    children: [
                      if (isTechnician || isSuperAdmin)
                        BlocProvider(
                          create: (context) => AnalyticsCubit(),
                          child: HomeScreen(key: homeGlobalKey),
                        ),
                      if (isTechnician || isSuperAdmin)
                        BlocProvider(
                          create: (context) => GetComplaintsCubit(),
                          child: TaskScreen(
                            key: taskGlobalKey,
                            //selectedFilter: NotificationService.comeFromNotification ? ComplaintFilter.pending : ComplaintFilter.all,
                          ),
                        ),
                      if (canComplain || isSuperAdmin)
                        BlocProvider(
                          create: (context) => GetDepartmentComplaintsCubit(),
                          child: DeptComplaintsScreen(
                            key: deptComplaintsGlobalKey,
                          ),
                        ),
                      const ProfileScreen(),
                    ],
                    //children: _tabs.map((e) => e.screen).toList(),
                  );
                }
                if (state is UserDetailsFetchFailure) {
                  return CustomErrorWidget(errorMessage: state.errorMessage, onRetry: context.read<UserDetailsCubit>().fetchUserDetails);
                }
                if (state is UserDetailsFetchProgress) {
                  return const DashboardShimmerWidget();
                }
                return const SizedBox();
              },
            ),
            bottomNavigationBar: BlocBuilder<UserDetailsCubit, UserDetailsState>(
              builder: (context, state) {
                if (state is UserDetailsFetchSuccess) {
                  return MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,

                    child: Container(
                      decoration: const BoxDecoration(
                        boxShadow: <BoxShadow>[BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                      ),
                      child: BottomAppBar(
                        color: Theme.of(context).colorScheme.surface,
                        padding: EdgeInsets.zero,
                        child: LayoutBuilder(
                          builder: (context, boxConstraints) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(_tabs.length, (index) {
                                return Expanded(
                                  child: BottomNavItemContainer(
                                    boxConstraints: boxConstraints,
                                    currentIndex: currentIndex,
                                    bottomNavItem: _tabs[index].item,
                                    animationController: _animationController,
                                    index: index,
                                    onTap: (clickedIndex) {
                                      _currentIndexNotifier.value = clickedIndex;
                                      _animationController.forward(from: 0);
                                    },
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        );
      },
    );
  }
}

enum BottomTabType {
  home,
  tasks,
  departmentComplaints,
  profile,
}

class BottomTab {
  const BottomTab({
    required this.type,
    required this.item,
    required this.screen,
  });
  final BottomTabType type;
  final BottomNavItem item;
  final Widget screen;
}
