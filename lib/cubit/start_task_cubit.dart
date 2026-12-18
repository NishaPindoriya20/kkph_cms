import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class StartTaskState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StartTaskInitial extends StartTaskState {}

class StartTaskProgress extends StartTaskState {}

class StartTaskSuccess extends StartTaskState {
  StartTaskSuccess({required this.data});

  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [data];
}

class StartTaskFailure extends StartTaskState {
  StartTaskFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class StartTaskCubit extends Cubit<StartTaskState> {
  StartTaskCubit() : super(StartTaskInitial());

  final ComplaintsRepository _repository = ComplaintsRepository();

  Future<void> startTask({
    required int complaintId,
  }) async {
    emit(StartTaskProgress());

    try {
      final result = await _repository.updateComplaints(complaintId: complaintId, action: 'start_work');

      emit(StartTaskSuccess(data: result));
    } on ApiException catch (e) {
      emit(StartTaskFailure(errorMessage: e.errorMessageKey));
    }
  }
}
