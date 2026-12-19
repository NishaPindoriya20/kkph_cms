import 'package:complain_management/cubit/analytics_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';

import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/screens/bottom_navbar_screen.dart';
import 'package:complain_management/screens/task_screen.dart';
import 'package:complain_management/screens/widgets/dashboard_shimmer_widget.dart';

import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/custom_shimmer_widget.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final GlobalKey<HomeScreenState> homeGlobalKey = GlobalKey<HomeScreenState>();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    context.read<AnalyticsCubit>().fetchAnalyticsDetails();

    super.initState();
  }

  void updateAnalyticsLocally({required StatusType oldStatus, required StatusType newStatus}) {
    context.read<AnalyticsCubit>().updateAnalyticsLocally(
      oldStatus: oldStatus,
      newStatus: newStatus,
    );
  }

  void increasePendingCount() {
    context.read<AnalyticsCubit>().increasePendingCount();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AnalyticsCubit>().fetchAnalyticsDetails();
      },
      child: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: Column(
          children: [
            Expanded(child: _buildStatusWidgets(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusWidgets(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AnalyticsCubit, AnalyticsState>(
      builder: (context, state) {
        if (state is AnalyticsFetchProgress) {
          return const DashboardShimmerWidget();
        }
        if (state is AnalyticsFetchSuccess) {
          return _buildAnalyticsSuccessWidget(context, theme, state);
        }
        if (state is AnalyticsFetchFailure) {
          return CustomErrorWidget(
            errorMessage: state.errorMessage,
            onRetry: () {
              context.read<AnalyticsCubit>().fetchAnalyticsDetails();
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildAnalyticsSuccessWidget(BuildContext context, ThemeData theme, AnalyticsFetchSuccess state) {
    final isSuperAdmin = context.read<UserDetailsCubit>().isSuperAdmin();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('taskAnalyticsLbl'),
                  style: TextStyle(
                    fontSize: 22.sp(context),
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),

                Text(
                  context.tr('currentStatusOverviewLbl'),
                  style: TextStyle(
                    fontSize: 15.sp(context),
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 15.sp(context)),
        Expanded(
          child: ListView(
            children: [
              if (isSuperAdmin)
                statusCard(
                  context: context,
                  title: 'totalLbl',
                  subtitle: 'totalTasksLbl',
                  count: state.analyticsData.totalCount.toString(),
                  onTap: () {},
                  baseColor: const Color(0xFF00A6A6),
                  icon: Icons.list_alt_rounded,
                ),
              if (isSuperAdmin)
                statusCard(
                  context: context,
                  title: 'openLbl',
                  subtitle: 'yetToAssignedLbl',
                  count: state.analyticsData.openCount.toString(),
                  onTap: () {},
                  baseColor: const Color(0xFFFF3B30),
                  icon: Icons.hourglass_top_rounded,
                ),
              statusCard(
                context: context,
                title: 'pendingLbl',
                subtitle: 'taskWaitingToBestartedLbl',
                count: state.analyticsData.pendingCount.toString(),
                onTap: isSuperAdmin
                    ? () {}
                    : () {
                        dashboardKey.currentState?.changeTab(1);

                        Future.delayed(const Duration(milliseconds: 100), () {
                          taskGlobalKey.currentState?.openStatusFilter(
                            StatusType.assigned,
                          );
                          // taskGlobalKey.currentState?.openFilter(
                          //   ComplaintFilter.pending,
                          // );
                        });
                      },
                baseColor: const Color(0xFFFF9500),
                icon: Icons.access_time_filled_rounded,
              ),
              statusCard(
                context: context,
                title: 'inProgressLbl',
                subtitle: 'tasksCurrentlyInProgressLbl',
                count: state.analyticsData.inProgressCount.toString(),
                onTap: isSuperAdmin
                    ? () {}
                    : () {
                        dashboardKey.currentState?.changeTab(1);

                        Future.delayed(const Duration(milliseconds: 100), () {
                          taskGlobalKey.currentState?.openStatusFilter(
                            StatusType.inProgress,
                          );
                          // taskGlobalKey.currentState?.openFilter(
                          //   ComplaintFilter.inProgress,
                          // );
                        });
                      },
                baseColor: const Color(0xFF3478F6),
                icon: Icons.timeline_rounded,
              ),

              statusCard(
                context: context,
                title: 'onHoldLbl',
                subtitle: 'tasksOnTemporaryholdLbl',
                count: state.analyticsData.onHoldCount.toString(),
                onTap: isSuperAdmin
                    ? () {}
                    : () {
                        dashboardKey.currentState?.changeTab(1);

                        Future.delayed(const Duration(milliseconds: 100), () {
                          taskGlobalKey.currentState?.openStatusFilter(
                            StatusType.onHold,
                          );
                          // taskGlobalKey.currentState?.openFilter(
                          //   ComplaintFilter.onHold,
                          // );
                        });
                      },
                baseColor: const Color(0xFF5856D6),
                icon: Icons.pause_circle_filled_rounded,
              ),
              statusCard(
                context: context,
                title: 'completedLbl',
                subtitle: 'tasksCompletedSuccessfullyLbl',
                count: state.analyticsData.completedCount.toString(),
                onTap: isSuperAdmin
                    ? () {}
                    : () {
                        dashboardKey.currentState?.changeTab(1);
                        Future.delayed(const Duration(milliseconds: 100), () {
                          taskGlobalKey.currentState?.openStatusFilter(
                            StatusType.completed,
                          );
                          // taskGlobalKey.currentState?.openFilter(
                          //   ComplaintFilter.completed,
                          // );
                        });
                      },
                baseColor: const Color(0xFF34C759),
                icon: Icons.check_circle_rounded,
              ),
              statusCard(
                context: context,
                title: 'closedLbl',
                subtitle: 'tasksClosedLbl',
                count: state.analyticsData.closedCount.toString(),
                onTap: isSuperAdmin
                    ? () {}
                    : () {
                        dashboardKey.currentState?.changeTab(1);
                        Future.delayed(const Duration(milliseconds: 100), () {
                          taskGlobalKey.currentState?.openStatusFilter(
                            StatusType.closed,
                          );
                          // taskGlobalKey.currentState?.openFilter(
                          //   ComplaintFilter.closed,
                          // );
                        });
                      },
                baseColor: const Color(0xFF8E8E93),
                icon: Icons.archive_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget statusCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String count,
    required VoidCallback onTap,
    required Color baseColor,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.sp(context)),
        padding: EdgeInsets.all(16.sp(context)),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20.sp(context)),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 42.sp(context),
                  height: 42.sp(context),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        baseColor.withValues(alpha: 0.4),
                        baseColor.withValues(alpha: 0),
                      ],
                      radius: 0.6,
                    ),
                  ),
                ),
                Container(
                  width: 32.sp(context),
                  height: 32.sp(context),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        baseColor.withValues(alpha: 0.85),
                        baseColor,
                      ],
                    ),
                  ),
                  child: Icon(icon, color: theme.colorScheme.onPrimary, size: 22.sp(context)),
                ),
              ],
            ),
            SizedBox(width: 14.sp(context)),

            // Center Texts: Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.tr(title),
                    style: TextStyle(
                      fontSize: 16.sp(context),
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 4.sp(context)),
                  Text(
                    context.tr(subtitle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp(context),
                      fontWeight: FontWeight.w400,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.sp(context)),

            // Right Side: Count & Trend Pill
            Text(
              count,
              style: TextStyle(
                fontSize: 20.sp(context),
                fontWeight: FontWeight.bold,
                color: baseColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
