import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class GetDepartmentComplaintsState extends Equatable {
  const GetDepartmentComplaintsState();
  @override
  List<Object?> get props => [];
}

class GetDepartmentComplaintsInitial extends GetDepartmentComplaintsState {}

class GetDepartmentComplaintsFetchProgress extends GetDepartmentComplaintsState {}

class GetDepartmentComplaintsFetchSuccess extends GetDepartmentComplaintsState {
  const GetDepartmentComplaintsFetchSuccess({
    required this.total,
    required this.departmentId,
    required this.status,
    required this.priority,
    required this.wardId,
    required this.roomIds,
    required this.date,
    required this.searchQuery,
    required this.departmentComplaints,
    required this.complaintId,
    this.isError = false,
    this.isLoading = false,
  });

  final List<ComplaintListModel> departmentComplaints;
  final String searchQuery;
  final String status;
  final String priority;
  final int departmentId;
  final int complaintId;
  final int wardId;
  final List<int> roomIds;
  final String date;
  final bool isLoading;
  final bool isError;
  final int total;

  bool get isFilterApplied => date.isNotEmpty || wardId != 0 || roomIds.isNotEmpty;

  GetDepartmentComplaintsFetchSuccess copyWith({
    List<ComplaintListModel>? departmentComplaints,
    String? searchQuery,
    String? status,
    String? priority,
    int? departmentId,
    int? wardId,
    int? complaintId,
    List<int>? roomIds,
    String? date,
    bool? isLoading,
    bool? isError,
    int? total,
  }) {
    return GetDepartmentComplaintsFetchSuccess(
      departmentComplaints: departmentComplaints ?? this.departmentComplaints,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      departmentId: departmentId ?? this.departmentId,
      wardId: wardId ?? this.wardId,
      roomIds: roomIds ?? this.roomIds,
      date: date ?? this.date,
      complaintId: complaintId ?? this.complaintId,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [departmentComplaints, total, searchQuery, status, priority, departmentId, wardId, roomIds, date, complaintId, isLoading, isError];
}

class GetDepartmentComplaintsFetchFailure extends GetDepartmentComplaintsState {
  const GetDepartmentComplaintsFetchFailure({required this.errorMessage});
  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class GetDepartmentComplaintsCubit extends Cubit<GetDepartmentComplaintsState> {
  GetDepartmentComplaintsCubit({DeptComplaintsRepository? repository}) : _repository = repository ?? DeptComplaintsRepository(), super(GetDepartmentComplaintsInitial());

  final DeptComplaintsRepository _repository;

  Future<void> getDepartmentComplaints({
    String status = '',
    String priority = '',
    int departmentId = 0,
    String searchQuery = '',
    String date = '',
    int wardId = 0,
    int complaintId = 0,
    List<int> roomIds = const [],
  }) async {
    emit(GetDepartmentComplaintsFetchProgress());

    try {
      final result = await _repository.fetchDepartmentComplaints(
        complaintId: complaintId,
        status: status,
        priority: priority,
        departmentId: departmentId,
        roomIds: roomIds,
        wardId: wardId,
        searchQuery: searchQuery,
        limit: apiCallLimit,
        date: date,
      );

      if (!isClosed) {
        emit(
          GetDepartmentComplaintsFetchSuccess(
            complaintId: complaintId,
            departmentComplaints: result.complaints,
            total: result.total,
            searchQuery: searchQuery,
            status: status,
            priority: priority,
            departmentId: departmentId,
            date: date,
            wardId: wardId,
            roomIds: roomIds,
          ),
        );
      }
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(GetDepartmentComplaintsFetchFailure(errorMessage: e.errorMessageKey));
      }
    }
  }

  bool hasMore() {
    if (state is GetDepartmentComplaintsFetchSuccess) {
      final currentState = state as GetDepartmentComplaintsFetchSuccess;
      return currentState.total > currentState.departmentComplaints.length;
    }
    return false;
  }

  Future<void> loadMoreDepartmentComplaints() async {
    if (state is! GetDepartmentComplaintsFetchSuccess) return;
    final currentState = state as GetDepartmentComplaintsFetchSuccess;
    if (currentState.isLoading) return;

    emit(currentState.copyWith(isLoading: true));

    try {
      final result = await _repository.fetchDepartmentComplaints(
        complaintId: currentState.complaintId,
        status: currentState.status,
        priority: currentState.priority,
        departmentId: currentState.departmentId,
        wardId: currentState.wardId,
        roomIds: currentState.roomIds,
        searchQuery: currentState.searchQuery,
        date: currentState.date,
        limit: apiCallLimit,
        offset: currentState.departmentComplaints.length,
      );

      emit(
        currentState.copyWith(
          departmentComplaints: [...currentState.departmentComplaints, ...result.complaints],
          total: result.total,
          isLoading: false,
          isError: false,
        ),
      );
    } on ApiException {
      emit(currentState.copyWith(isLoading: false, isError: true));
    }
  }

  void addDepartmentComplaintLocally({required ComplaintListModel complaint}) {
    if (state is GetDepartmentComplaintsFetchSuccess) {
      final currentState = state as GetDepartmentComplaintsFetchSuccess;
      emit(
        currentState.copyWith(
          departmentComplaints: [complaint, ...currentState.departmentComplaints],
          total: currentState.total + 1,
        ),
      );
    }
  }

  void changeComplaintsStatusLocally({required int complaintId, required StatusType newStatus}) {
    if (state is GetDepartmentComplaintsFetchSuccess) {
      final currentState = state as GetDepartmentComplaintsFetchSuccess;
      final updatedList = currentState.departmentComplaints.map((c) {
        return c.id == complaintId ? c.copyWith(status: newStatus) : c;
      }).toList();
      emit(currentState.copyWith(departmentComplaints: updatedList));
    }
  }
}
// import 'package:complain_management/Api/api.dart';
// import 'package:complain_management/constants/constant.dart';
// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/repository/dept_complaints_repository.dart';
// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// abstract class GetDepartmentComplaintsState extends Equatable {}

// class GetDepartmentComplaintsInitial extends GetDepartmentComplaintsState {
//   @override
//   List<Object?> get props => [];
// }

// class GetDepartmentComplaintsFetchProgress extends GetDepartmentComplaintsState {
//   @override
//   List<Object?> get props => [];
// }

// class GetDepartmentComplaintsFetchSuccess extends GetDepartmentComplaintsState {
//   GetDepartmentComplaintsFetchSuccess({
//     required this.total,
//     required this.departmentId,
//     required this.status,
//     required this.priority,
//     required this.wardId,
//     required this.roomIds,
//     required this.date,
//     required this.searchQuery,
//     required this.departmentComplaints,
//     required this.complaintId,
//     this.isError = false,
//     this.isLoading = false,
//   });

//   final List<ComplaintListModel> departmentComplaints;
//   final String searchQuery;
//   final String status;
//   final String priority;
//   final int departmentId;
//   final int complaintId;
//   final int wardId;
//   final List<int> roomIds;
//   final String date;
//   final bool isLoading;
//   final bool isError;
//   final int total;

//   GetDepartmentComplaintsFetchSuccess copyWith({
//     List<ComplaintListModel>? departmentComplaints,
//     String? searchQuery,
//     String? status,
//     String? priority,
//     int? departmentId,
//     int? wardId,
//     int? complaintId,
//     List<int>? roomIds,
//     String? date,
//     bool? isLoading,
//     bool? isError,
//     int? total,
//   }) {
//     return GetDepartmentComplaintsFetchSuccess(
//       departmentComplaints: departmentComplaints ?? this.departmentComplaints,
//       searchQuery: searchQuery ?? this.searchQuery,
//       status: status ?? this.status,
//       priority: priority ?? this.priority,
//       departmentId: departmentId ?? this.departmentId,
//       wardId: wardId ?? this.wardId,
//       roomIds: roomIds ?? this.roomIds,
//       date: date ?? this.date,
//       complaintId: complaintId ?? this.complaintId,
//       isLoading: isLoading ?? this.isLoading,
//       isError: isError ?? this.isError,
//       total: total ?? this.total,
//     );
//   }

//   @override
//   List<Object?> get props => [
//     departmentComplaints,
//     total,
//     searchQuery,
//     status,
//     priority,
//     departmentId,
//     wardId,
//     roomIds,
//     date,
//     complaintId,
//     isLoading,
//     isError,
//   ];
// }

// class GetDepartmentComplaintsFetchFailure extends GetDepartmentComplaintsState {
//   GetDepartmentComplaintsFetchFailure({required this.errorMessage});

//   final String errorMessage;
//   @override
//   List<Object?> get props => [errorMessage];
// }

// class GetDepartmentComplaintsCubit extends Cubit<GetDepartmentComplaintsState> {
//   GetDepartmentComplaintsCubit() : super(GetDepartmentComplaintsInitial());
//   final DeptComplaintsRepository _repository = DeptComplaintsRepository();

//   Future<void> getDepartmentComplaints({
//     String status = '',
//     String priority = '',
//     int departmentId = 0,
//     String searchQuery = '',
//     String date = '',
//     int wardId = 0,
//     int complaintId = 0,
//     List<int> roomIds = const [],
//   }) async {
//     emit(GetDepartmentComplaintsFetchProgress());

//     try {
//       final result = await _repository.fetchDepartmentComplaints(
//         complaintId: complaintId,
//         status: status,
//         priority: priority,
//         departmentId: departmentId,
//         roomIds: roomIds,
//         wardId: wardId,
//         searchQuery: searchQuery,
//         limit: apiCallLimit,
//         date: date,
//       );

//       if (!isClosed) {
//         emit(
//           GetDepartmentComplaintsFetchSuccess(
//             complaintId: complaintId,
//             departmentComplaints: result.complaints,
//             total: result.total,
//             searchQuery: searchQuery,
//             status: status,
//             priority: priority,
//             departmentId: departmentId,
//             date: date,
//             wardId: wardId,
//             roomIds: roomIds,
//           ),
//         );
//       }
//     } on ApiException catch (e) {
//       emit(
//         GetDepartmentComplaintsFetchFailure(
//           errorMessage: e.errorMessageKey,
//         ),
//       );
//     }
//   }

//   bool hasMore() {
//     if (state is GetDepartmentComplaintsFetchSuccess) {
//       final currentState = state as GetDepartmentComplaintsFetchSuccess;
//       return currentState.total > currentState.departmentComplaints.length;
//     }

//     return false;
//   }

//   Future<void> loadMoreDepartmentComplaints() async {
//     if (state is! GetDepartmentComplaintsFetchSuccess) return;

//     final currentState = state as GetDepartmentComplaintsFetchSuccess;

//     if (currentState.isLoading) return;

//     emit(currentState.copyWith(isLoading: true));

//     try {
//       final result = await _repository.fetchDepartmentComplaints(
//         complaintId: currentState.complaintId,
//         status: currentState.status,
//         priority: currentState.priority,
//         departmentId: currentState.departmentId,
//         wardId: currentState.wardId,
//         roomIds: currentState.roomIds,
//         searchQuery: currentState.searchQuery,
//         date: currentState.date,
//         limit: apiCallLimit,
//         offset: currentState.departmentComplaints.length,
//       );

//       final updatedDepartmentComplaints = List<ComplaintListModel>.from(currentState.departmentComplaints)..addAll(result.complaints);

//       emit(
//         currentState.copyWith(departmentComplaints: updatedDepartmentComplaints, total: result.total, isLoading: false, isError: false),
//       );
//     } on ApiException {
//       emit(
//         currentState.copyWith(isLoading: false, isError: true),
//       );
//     }
//   }

//   void addDepartmentComplaintLocally({
//     required ComplaintListModel complaint,
//   }) {
//     if (state is! GetDepartmentComplaintsFetchSuccess) return;

//     final currentState = state as GetDepartmentComplaintsFetchSuccess;

//     final updatedDepartmentComplaints = [
//       complaint,
//       ...currentState.departmentComplaints,
//     ];

//     emit(
//       currentState.copyWith(departmentComplaints: updatedDepartmentComplaints),
//     );
//   }

//   void changeComplaintsStatusLocally({
//     required int complaintId,
//     required StatusType newStatus,
//   }) {
//     if (state is! GetDepartmentComplaintsFetchSuccess) return;

//     final currentState = state as GetDepartmentComplaintsFetchSuccess;

//     final updatedDepartmentComplaints = currentState.departmentComplaints.map((complaint) {
//       if (complaint.id == complaintId) {
//         return complaint.copyWith(status: newStatus);
//       }
//       return complaint;
//     }).toList();

//     emit(
//       currentState.copyWith(departmentComplaints: updatedDepartmentComplaints),
//     );
//   }
// }
// get_department_complaints_cubit.dart
