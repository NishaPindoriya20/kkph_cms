import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CloseComplaintsState extends Equatable {}

class CloseComplaintsInitial extends CloseComplaintsState {
  @override
  List<Object?> get props => [];
}

class CloseComplaintsProgress extends CloseComplaintsState {
  @override
  List<Object?> get props => [];
}

class CloseComplaintsSuccess extends CloseComplaintsState {
  CloseComplaintsSuccess({required this.complaintId});
  final int complaintId;
  @override
  List<Object?> get props => [complaintId];
}

class CloseComplaintsFailure extends CloseComplaintsState {
  CloseComplaintsFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [];
}

class CloseComplaintsCubit extends Cubit<CloseComplaintsState> {
  CloseComplaintsCubit() : super(CloseComplaintsInitial());

  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> closeComplaints({required int complaintId}) async {
    emit(CloseComplaintsProgress());

    try {
      await _repository.closeDepartmentComplaints(
        complaintId: complaintId,
      );

      emit(CloseComplaintsSuccess(complaintId: complaintId));
    } on ApiException catch (e) {
      emit(CloseComplaintsFailure(errorMessage: e.errorMessageKey));
    }
  }
}
