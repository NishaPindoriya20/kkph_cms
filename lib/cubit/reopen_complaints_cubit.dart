import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class ReopenComplaintsState extends Equatable {}

class ReopenComplaintsInitial extends ReopenComplaintsState {
  @override
  List<Object?> get props => [];
}

class ReopenComplaintsProgress extends ReopenComplaintsState {
  @override
  List<Object?> get props => [];
}

class ReopenComplaintsSuccess extends ReopenComplaintsState {
  ReopenComplaintsSuccess({required this.complaintId});
  final int complaintId;
  @override
  List<Object?> get props => [complaintId];
}

class ReopenComplaintsFailure extends ReopenComplaintsState {
  ReopenComplaintsFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [];
}

class ReopenComplaintsCubit extends Cubit<ReopenComplaintsState> {
  ReopenComplaintsCubit() : super(ReopenComplaintsInitial());

  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> reopenComplaints({required int complaintId}) async {
    emit(ReopenComplaintsProgress());

    try {
      await _repository.reopenDepartmentComplaints(
        complaintId: complaintId,
      );

      emit(ReopenComplaintsSuccess(complaintId: complaintId));
    } on ApiException catch (e) {
      emit(ReopenComplaintsFailure(errorMessage: e.errorMessageKey));
    }
  }
}
