import 'dart:io';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CreateComplaintsState extends Equatable {}

class CreateComplaintsInitial extends CreateComplaintsState {
  @override
  List<Object?> get props => [];
}

class CreateComplaintsProgress extends CreateComplaintsState {
  @override
  List<Object?> get props => [];
}

class CreateComplaintsSuccess extends CreateComplaintsState {
  CreateComplaintsSuccess({required this.complaint});

  final ComplaintListModel complaint;

  @override
  List<Object?> get props => [complaint];
}

class CreateComplaintsFailure extends CreateComplaintsState {
  CreateComplaintsFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class CreateComplaintsCubit extends Cubit<CreateComplaintsState> {
  CreateComplaintsCubit() : super(CreateComplaintsInitial());

  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> createComplaints({
    required int complaintDepartmentId,
    required int complaintWardId,
    required String complainantName,
    required String description,
    int complaintRoomId = 0,
    int complaintBedId = 0,
    String complainantPhone = '',
    List<File>? images,
    File? videoUrl,
    File? audioUrl,
  }) async {
    emit(CreateComplaintsProgress());

    try {
      final result = await _repository.createComplaint(
        complaintDepartmentId: complaintDepartmentId,
        complaintWardId: complaintWardId,
        complaintRoomId: complaintRoomId,
        complaintBedId: complaintBedId,
        complainantName: complainantName,
        complainantPhone: complainantPhone,
        description: description,
        images: images,
        videoUrl: videoUrl,
        audioUrl: audioUrl,
      );

      emit(CreateComplaintsSuccess(complaint: result.complaints));
    } on ApiException catch (e) {
      emit(CreateComplaintsFailure(errorMessage: e.errorMessageKey));
    }
  }
}
