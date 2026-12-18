import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/user_repository.dart';

import 'package:hydrated_bloc/hydrated_bloc.dart';

abstract class LogOutState {}

class LogOutInitial extends LogOutState {}

class LogOutProgress extends LogOutState {
  LogOutProgress();
}

class LogOutSuccess extends LogOutState {
  LogOutSuccess();
}

class LogOutFailure extends LogOutState {
  LogOutFailure(this.errorMessage);

  final String errorMessage;
}

class LogOutCubit extends Cubit<LogOutState> {
  LogOutCubit() : super(LogOutInitial());
  final UserRepository _repository = UserRepository();

  //to LogOut user
  Future<void> logOutUser() async {
    emit(LogOutProgress());
    try {
      await _repository.signOutUser();

      emit(LogOutSuccess());
    } on ApiException catch (e) {
      emit(LogOutFailure(e.errorMessageKey));
    }
  }
}
