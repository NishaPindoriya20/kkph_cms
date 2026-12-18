import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class HoldTaskState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HoldTaskInitial extends HoldTaskState {}

class HoldTaskProgress extends HoldTaskState {}

class HoldTaskSuccess extends HoldTaskState {
  HoldTaskSuccess({required this.data, required this.holdReason});

  final Map<String, dynamic> data;
  final String holdReason;

  @override
  List<Object?> get props => [data, holdReason];
}

class HoldTaskFailure extends HoldTaskState {
  HoldTaskFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class HoldTaskCubit extends Cubit<HoldTaskState> {
  HoldTaskCubit() : super(HoldTaskInitial());

  final ComplaintsRepository _repository = ComplaintsRepository();

  Future<void> holdTask({required int complaintId, required String holdReason}) async {
    emit(HoldTaskProgress());

    try {
      final result = await _repository.updateComplaints(complaintId: complaintId, action: 'hold_work', holdReason: holdReason);

      emit(HoldTaskSuccess(data: result, holdReason: holdReason));
    } on ApiException catch (e) {
      emit(HoldTaskFailure(errorMessage: e.errorMessageKey));
    }
  }
}
