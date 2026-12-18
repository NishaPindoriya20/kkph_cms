import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/message_model.dart';
import 'package:complain_management/repository/dept_complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class SendMessageState extends Equatable {}

class SendMessageInitial extends SendMessageState {
  @override
  List<Object?> get props => [];
}

class SendMessageProgress extends SendMessageState {
  @override
  List<Object?> get props => [];
}

class SendMessageSuccess extends SendMessageState {
  SendMessageSuccess({required this.message, required this.complaintId , required this.messageData});

  final String message;
  final int complaintId;
  final MessageModel messageData;

  @override
  List<Object?> get props => [message];
}

class SendMessageFailure extends SendMessageState {
  SendMessageFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class SendMessageCubit extends Cubit<SendMessageState> {
  SendMessageCubit() : super(SendMessageInitial());

  final DeptComplaintsRepository _repository = DeptComplaintsRepository();

  Future<void> sendMessage({
    required int complaintId,
    required String message,
  }) async {
    emit(SendMessageProgress());

    try {
    final result =  await _repository.sendMessages(complaintId: complaintId, message: message);

      emit(SendMessageSuccess(message: message, complaintId: complaintId , messageData: result));
    } on ApiException catch (e) {
      emit(SendMessageFailure(errorMessage: e.errorMessageKey));
    }
  }
}
