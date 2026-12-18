import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/analytics_model.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/repository/analytics_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AnalyticsState extends Equatable {}

class AnalyticsInitial extends AnalyticsState {
  @override
  List<Object?> get props => [];
}

class AnalyticsFetchProgress extends AnalyticsState {
  @override
  List<Object?> get props => [];
}

class AnalyticsFetchSuccess extends AnalyticsState {
  AnalyticsFetchSuccess({required this.analyticsData});

  final AnalyticsModel analyticsData;

  @override
  List<Object?> get props => [analyticsData];
}

class AnalyticsFetchFailure extends AnalyticsState {
  AnalyticsFetchFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit() : super(AnalyticsInitial());

  final AnalyticsRepository _repository = AnalyticsRepository();

  Future<void> fetchAnalyticsDetails() async {
    emit(AnalyticsFetchProgress());
    try {
      final result = await _repository.getComplaintAnalytics();
      if (!isClosed) {
        emit(AnalyticsFetchSuccess(analyticsData: result));
      }
    } on ApiException catch (e) {
      emit(AnalyticsFetchFailure(errorMessage: e.errorMessageKey));
    }
  }

  // void updateAnalyticsLocally({
  //   required StatusType oldStatus,
  //   required StatusType newStatus,
  // }) {
  //   if (state is! AnalyticsFetchSuccess) return;

  //   final currentState = state as AnalyticsFetchSuccess;
  //   final data = currentState.analyticsData;

  //   emit(
  //     AnalyticsFetchSuccess(
  //       analyticsData: data.copyWith(
  //         pendingCount: data.pendingCount + (newStatus == StatusType.assigned ? 1 : 0) - (oldStatus == StatusType.assigned ? 1 : 0),

  //         inProgressCount: data.inProgressCount + (newStatus == StatusType.inProgress ? 1 : 0) - (oldStatus == StatusType.inProgress ? 1 : 0),

  //         onHoldCount: data.onHoldCount + (newStatus == StatusType.onHold ? 1 : 0) - (oldStatus == StatusType.onHold ? 1 : 0),

  //         completedCount: data.completedCount + (newStatus == StatusType.completed ? 1 : 0) - (oldStatus == StatusType.completed ? 1 : 0),

  //         closedCount: data.closedCount + (newStatus == StatusType.closed ? 1 : 0) - (oldStatus == StatusType.closed ? 1 : 0),
  //       ),
  //     ),
  //   );
  // }

  void increasePendingCount() {
    if (state is! AnalyticsFetchSuccess) return;

    final currentState = state as AnalyticsFetchSuccess;
    final data = currentState.analyticsData;

    emit(
      AnalyticsFetchSuccess(
        analyticsData: data.copyWith(
          pendingCount: data.pendingCount + 1,
        ),
      ),
    );
  }

  void updateAnalyticsLocally({
    required StatusType oldStatus,
    required StatusType newStatus,
  }) {
    if (oldStatus == newStatus) return;

    final currentState = state;
    if (currentState is! AnalyticsFetchSuccess) return;

    final data = currentState.analyticsData;

    emit(
      AnalyticsFetchSuccess(
        analyticsData: data.copyWith(
          pendingCount: _updateCount(
            data.pendingCount,
            StatusType.assigned,
            oldStatus,
            newStatus,
          ),
          inProgressCount: _updateCount(
            data.inProgressCount,
            StatusType.inProgress,
            oldStatus,
            newStatus,
          ),
          onHoldCount: _updateCount(
            data.onHoldCount,
            StatusType.onHold,
            oldStatus,
            newStatus,
          ),
          completedCount: _updateCount(
            data.completedCount,
            StatusType.completed,
            oldStatus,
            newStatus,
          ),
          closedCount: _updateCount(
            data.closedCount,
            StatusType.closed,
            oldStatus,
            newStatus,
          ),
        ),
      ),
    );
  }

  int _updateCount(
    int current,
    StatusType target,
    StatusType oldStatus,
    StatusType newStatus,
  ) {
    var value = current;

    if (oldStatus == target) value--;
    if (newStatus == target) value++;

    return value < 0 ? 0 : value;
  }
}
