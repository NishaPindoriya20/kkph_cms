
import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/user_repository.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

abstract class ChangePasswordState extends Equatable {}

class ChangePasswordInitial extends ChangePasswordState {
  @override
  List<Object?> get props => [];
}

class ChangePasswordFetchProgress extends ChangePasswordState {
  @override
  List<Object?> get props => [];
}

class ChangePasswordFetchSuccess extends ChangePasswordState {
  @override
  List<Object?> get props => [];
}

class ChangePasswordFetchFailure extends ChangePasswordState {
  ChangePasswordFetchFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit() : super(ChangePasswordInitial());
  final UserRepository _userProfileRepository = UserRepository();

  Future<void> changePassword({required String oldPassword, required String newPassword , required String newConfirmPassword}) async {
    emit(ChangePasswordFetchProgress());
    try {
      await _userProfileRepository.updatePassword(oldPassword: oldPassword, newPassword: newPassword , newConfirmPassword: newConfirmPassword);
      emit(ChangePasswordFetchSuccess());
    } on ApiException catch (e) {
      emit(ChangePasswordFetchFailure(errorMessage: e.errorMessageKey));
    }
  }
}
