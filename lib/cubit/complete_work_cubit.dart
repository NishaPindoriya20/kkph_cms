import 'dart:io';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CompleteTaskState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CompleteTaskInitial extends CompleteTaskState {}

class CompleteTaskProgress extends CompleteTaskState {}

class CompleteTaskSuccess extends CompleteTaskState {
  CompleteTaskSuccess({required this.data});

  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [data];
}

class CompleteTaskFailure extends CompleteTaskState {
  CompleteTaskFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class CompleteTaskCubit extends Cubit<CompleteTaskState> {
  CompleteTaskCubit() : super(CompleteTaskInitial());

  final ComplaintsRepository _repository = ComplaintsRepository();

  Future<void> completeTask({
    required int complaintId,
    required String completionNote,
    required List<File> proof,
  }) async {
    emit(CompleteTaskProgress());

    try {
      final result = await _repository.updateComplaints(
        complaintId: complaintId,
        action: 'complete_work',
        note: completionNote,
        proof: proof,
      );

      emit(CompleteTaskSuccess(data: result));
    } on ApiException catch (e) {
      emit(CompleteTaskFailure(errorMessage: e.errorMessageKey));
    }
  }
}
