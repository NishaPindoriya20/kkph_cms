// import 'package:complain_management/Api/api.dart';
// import 'package:complain_management/constants/constant.dart';
// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/repository/complaints_repository.dart';
// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// abstract class InProgressComplaintsState extends Equatable {}

// class InProgressComplaintsInitial extends InProgressComplaintsState {
//   @override
//   List<Object?> get props => [];
// }

// class InProgressComplaintsFetchProgress extends InProgressComplaintsState {
//   @override
//   List<Object?> get props => [];
// }

// class InProgressComplaintsFetchSuccess extends InProgressComplaintsState {
//   InProgressComplaintsFetchSuccess({
//     required this.total,

//     required this.complaints,
//     this.isError = false,
//     this.isLoading = false,
//   });

//   final List<ComplaintListModel> complaints;

//   final bool isLoading;
//   final bool isError;
//   final int total;

//   InProgressComplaintsFetchSuccess copyWith({
//     List<ComplaintListModel>? complaints,

//     bool? isLoading,
//     bool? isError,
//     int? total,
//   }) {
//     return InProgressComplaintsFetchSuccess(
//       complaints: complaints ?? this.complaints,

//       isLoading: isLoading ?? this.isLoading,
//       isError: isError ?? this.isError,
//       total: total ?? this.total,
//     );
//   }

//   @override
//   List<Object?> get props => [
//     complaints,
//     total,

//     isLoading,
//     isError,
//   ];
// }

// class InProgressComplaintsFetchFailure extends InProgressComplaintsState {
//   InProgressComplaintsFetchFailure({required this.errorMessage});

//   final String errorMessage;
//   @override
//   List<Object?> get props => [errorMessage];
// }

// class InProgressComplaintsCubit extends Cubit<InProgressComplaintsState> {
//   InProgressComplaintsCubit() : super(InProgressComplaintsInitial());
//   final ComplaintsRepository _repository = ComplaintsRepository();

//   Future<void> inProgressComplaints() async {
//     emit(InProgressComplaintsFetchProgress());

//     try {
//       final result = await _repository.fetchComplaints(
//         status: 'in_progress',
//         priority: '',
//         departmentId: 0,
//         searchQuery: '',
//         limit: apiCallLimit,
//         date: '',
//       );

//       if (!isClosed) {
//         emit(
//           InProgressComplaintsFetchSuccess(
//             complaints: result.complaints,
//             total: result.total,
//           ),
//         );
//       }
//     } on ApiException catch (e) {
//       emit(
//         InProgressComplaintsFetchFailure(
//           errorMessage: e.errorMessageKey,
//         ),
//       );
//     }
//   }

//   void updateInProgressTaskLocally({required int complaintId}) {
//     if (state is InProgressComplaintsFetchSuccess) {
//       final currentState = state as InProgressComplaintsFetchSuccess;

//       final updatedComplaints = currentState.complaints.where((e) => e.id != complaintId).toList();

//       emit(currentState.copyWith(complaints: updatedComplaints));
//     }
//   }
// }
