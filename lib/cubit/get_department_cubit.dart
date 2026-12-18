import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/model/department_model.dart';

import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class DepartmentState extends Equatable {}

class DepartmentInitial extends DepartmentState {
  @override
  List<Object?> get props => [];
}

class DepartmentFetchProgress extends DepartmentState {
  @override
  List<Object?> get props => [];
}

class DepartmentFetchSuccess extends DepartmentState {
  DepartmentFetchSuccess({required this.departments, required this.total, this.isLoading = false, this.isError = false});

  final List<DepartmentModel> departments;
  final int total;
  final bool isLoading;
  final bool isError;

  DepartmentFetchSuccess copyWith({List<DepartmentModel>? departments, int? total, bool? isLoading, bool? isError}) {
    return DepartmentFetchSuccess(departments: departments ?? this.departments, total: total ?? this.total, isLoading: isLoading ?? this.isLoading, isError: isError ?? this.isError);
  }

  @override
  List<Object?> get props => [departments];
}

class DepartmentFetchFailure extends DepartmentState {
  DepartmentFetchFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class DepartmentCubit extends Cubit<DepartmentState> {
  DepartmentCubit() : super(DepartmentInitial());

  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> fetchDepartments() async {
    emit(DepartmentFetchProgress());
    try {
      final result = await _repository.fetchDepartments(limit: apiCallLimit);
      if (!isClosed) {
        emit(DepartmentFetchSuccess(departments: result.departments, total: result.total));
      }
    } on ApiException catch (e) {
      emit(DepartmentFetchFailure(errorMessage: e.errorMessageKey));
    }
  }

  bool hasMore() {
    if (state is DepartmentFetchSuccess) {
      final currentState = state as DepartmentFetchSuccess;
      return currentState.total > currentState.departments.length;
    }

    return false;
  }

  Future<void> loadMoreDepartments() async {
    if (state is! DepartmentFetchSuccess) return;

    final currentState = state as DepartmentFetchSuccess;

    if (currentState.isLoading) return;

    emit(currentState.copyWith(isLoading: true));

    try {
      final result = await _repository.fetchDepartments(limit: apiCallLimit, offset: currentState.departments.length);

      final updatedDepartments = List<DepartmentModel>.from(currentState.departments)..addAll(result.departments);

      emit(currentState.copyWith(departments: updatedDepartments, total: result.total, isLoading: false, isError: false));
    } on ApiException {
      emit(currentState.copyWith(isLoading: false, isError: true));
    }
  }
}
