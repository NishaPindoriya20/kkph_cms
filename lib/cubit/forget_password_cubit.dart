
import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/user_repository.dart';
import 'package:equatable/equatable.dart';

import 'package:hydrated_bloc/hydrated_bloc.dart';

abstract class ForgotPasswordState extends Equatable {}

class ForgotPasswordInitial extends ForgotPasswordState {
  @override
  List<Object?> get props => [];
}

class ForgotPasswordFetchProgress extends ForgotPasswordState {
  @override
  List<Object?> get props => [];
}

class ForgotPasswordFetchSuccess extends ForgotPasswordState {
  @override
  List<Object?> get props => [];
}

class ForgotPasswordFetchFailure extends ForgotPasswordState {
  ForgotPasswordFetchFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit() : super(ForgotPasswordInitial());
  final UserRepository _repository = UserRepository();

  Future<void> forgotPassword({required String email}) async {
    emit(ForgotPasswordFetchProgress());
    try {
      await _repository.sendResetPasswordLink(email: email);
      emit(ForgotPasswordFetchSuccess());
    } on ApiException catch (e , st) {
      print('apns token error : $e $st');
      emit(ForgotPasswordFetchFailure(errorMessage: e.errorMessageKey));
    }
  }
}
