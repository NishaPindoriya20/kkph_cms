import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/model/message_model.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class GetMessageState extends Equatable {}

class GetMessageInitial extends GetMessageState {
  @override
  List<Object?> get props => [];
}

class GetMessageFetchProgress extends GetMessageState {
  @override
  List<Object?> get props => [];
}

class GetMessageFetchSuccess extends GetMessageState {
  GetMessageFetchSuccess({required this.complaintId, required this.messages, required this.total, this.isLoading = false, this.isError = false});

  final List<MessageModel> messages;
  final int total;
  final bool isLoading;
  final bool isError;
  final int complaintId;

  GetMessageFetchSuccess copyWith({
    List<MessageModel>? messages,
    int? total,
    bool? isLoading,
    bool? isError,
    int? complaintId,
  }) {
    return GetMessageFetchSuccess(
      complaintId: complaintId ?? this.complaintId,
      messages: messages ?? this.messages,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
    );
  }

  @override
  List<Object?> get props => [complaintId, messages, total, isLoading, isError];
}

class GetMessageFetchFailure extends GetMessageState {
  GetMessageFetchFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class GetMessageCubit extends Cubit<GetMessageState> {
  GetMessageCubit() : super(GetMessageInitial());
  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> fetchMessages({
    required int complaintId,
  }) async {
    emit(GetMessageFetchProgress());

    try {
      final result = await _repository.fetchMessages(complaintId: complaintId, limit: apiCallLimit);

      if (!isClosed) {
        emit(GetMessageFetchSuccess(complaintId: complaintId, messages: result.messages, total: result.total));
      }
    } on ApiException catch (e) {
      emit(GetMessageFetchFailure(errorMessage: e.errorMessageKey));
    }
  }

  bool hasMore() {
    if (state is GetMessageFetchSuccess) {
      final currentState = state as GetMessageFetchSuccess;
      return currentState.total > currentState.messages.length;
    }

    return false;
  }

  Future<void> loadMoreMessages() async {
    if (state is! GetMessageFetchSuccess) return;

    final currentState = state as GetMessageFetchSuccess;

    if (currentState.isLoading) return;

    emit(currentState.copyWith(isLoading: true));

    try {
      final result = await _repository.fetchMessages(complaintId: currentState.complaintId, limit: apiCallLimit, offset: currentState.messages.length);

      final updatedMessages = List<MessageModel>.from(currentState.messages)..addAll(result.messages);

      emit(currentState.copyWith(messages: updatedMessages, total: result.total, isLoading: false, isError: false));
    } on ApiException {
      emit(currentState.copyWith(isLoading: false, isError: true));
    }
  }

  void addMessageLocally({required MessageModel message}) {
    if (state is! GetMessageFetchSuccess) return;

    final currentState = state as GetMessageFetchSuccess;

    final updatedMessages = [
      ...currentState.messages,
      message,
    ];

    emit(
      currentState.copyWith(messages: updatedMessages),
    );
  }
}
