import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/repository/complaints_repository.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class GetComplaintsState extends Equatable {}

class GetComplaintsInitial extends GetComplaintsState {
  @override
  List<Object?> get props => [];
}

class GetComplaintsFetchProgress extends GetComplaintsState {
  @override
  List<Object?> get props => [];
}

class GetComplaintsFetchSuccess extends GetComplaintsState {
  GetComplaintsFetchSuccess({
    required this.total,
    required this.departmentId,
    required this.status,
    required this.priority,
    required this.wardId,
    required this.roomIds,
    required this.date,
    required this.searchQuery,
    required this.complaints,
    this.isError = false,
    this.isLoading = false,
  });

  final List<ComplaintListModel> complaints;
  final String searchQuery;
  final String status;
  final String priority;
  final int departmentId;
  final int wardId;
  final List<int> roomIds;
  final String date;
  final bool isLoading;
  final bool isError;
  final int total;

  GetComplaintsFetchSuccess copyWith({
    List<ComplaintListModel>? complaints,
    String? searchQuery,
    String? status,
    String? priority,
    int? departmentId,
    int? wardId,
    List<int>? roomIds,
    String? date,
    bool? isLoading,
    bool? isError,
    int? total,
  }) {
    return GetComplaintsFetchSuccess(
      complaints: complaints ?? this.complaints,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      departmentId: departmentId ?? this.departmentId,
      wardId: wardId ?? this.wardId,
      roomIds: roomIds ?? this.roomIds,
      date: date ?? this.date,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [
    complaints,
    total,
    searchQuery,
    status,
    priority,
    departmentId,
    date,
    isLoading,
    isError,
  ];
}

class GetComplaintsFetchFailure extends GetComplaintsState {
  GetComplaintsFetchFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class GetComplaintsCubit extends Cubit<GetComplaintsState> {
  GetComplaintsCubit() : super(GetComplaintsInitial());
  final ComplaintsRepository _repository = ComplaintsRepository();

  Future<void> getComplaints({String status = '', String priority = '', int departmentId = 0, String searchQuery = '', String date = '', int wardId = 0, List<int> roomIds = const []}) async {
    emit(GetComplaintsFetchProgress());

    try {
      final result = await _repository.fetchComplaints(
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
          GetComplaintsFetchSuccess(
            complaints: result.complaints,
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
      emit(
        GetComplaintsFetchFailure(
          errorMessage: e.errorMessageKey,
        ),
      );
    }
  }

  bool hasMore() {
    if (state is GetComplaintsFetchSuccess) {
      final currentState = state as GetComplaintsFetchSuccess;
      return currentState.total > currentState.complaints.length;
    }

    return false;
  }

  Future<void> loadMoreComplaints() async {
    if (state is! GetComplaintsFetchSuccess) return;

    final currentState = state as GetComplaintsFetchSuccess;

    if (currentState.isLoading) return;

    emit(currentState.copyWith(isLoading: true));

    try {
      final result = await _repository.fetchComplaints(
        status: currentState.status,
        priority: currentState.priority,
        departmentId: currentState.departmentId,
        wardId: currentState.wardId,
        roomIds: currentState.roomIds,
        searchQuery: currentState.searchQuery,
        date: currentState.date,
        limit: apiCallLimit,
        offset: currentState.complaints.length,
      );

      final updatedComplaints = List<ComplaintListModel>.from(currentState.complaints)..addAll(result.complaints);

      emit(
        currentState.copyWith(
          complaints: updatedComplaints,
          total: result.total,
          isLoading: false,
          isError: false,
        ),
      );
    } on ApiException {
      emit(
        currentState.copyWith(
          isLoading: false,
          isError: true,
        ),
      );
    }
  }

  void updateTaskLocally({
    required int complaintId,
    required StatusType newStatus,
    required String currentFilterStatus,
    required String holdReason,
    required String completionNote,
    required List<TechnicianImageModel> proofImages,
    required String videoUrl,
  }) {
    if (state is! GetComplaintsFetchSuccess) return;

    final currentState = state as GetComplaintsFetchSuccess;

    final updatedComplaints = currentState.complaints.map((complaint) {
      if (complaint.id == complaintId) {
        return complaint.copyWith(status: newStatus, holdReason: holdReason, completionNote: completionNote, technicianImages: proofImages, technicianVideo: videoUrl);
      }
      return complaint;
    }).toList();

    final filteredComplaints = currentFilterStatus.isEmpty
        ? updatedComplaints
        : updatedComplaints.where((complaint) {
            return complaint.status.apiName == currentFilterStatus;
          }).toList();

    emit(
      currentState.copyWith(
        complaints: filteredComplaints,
      ),
    );
  }
}
