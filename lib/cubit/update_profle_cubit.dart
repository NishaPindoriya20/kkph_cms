import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/userModel.dart';
import 'package:complain_management/repository/user_repository.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

abstract class UpdateProfileState extends Equatable {}

class UpdateProfileInitial extends UpdateProfileState {
  @override
  List<Object?> get props => [];
}

class UpdateProfileFetchProgress extends UpdateProfileState {
  @override
  List<Object?> get props => [];
}

class UpdateProfileFetchSuccess extends UpdateProfileState {
  UpdateProfileFetchSuccess({
    required this.updateProfile,
  });

  final UserModel updateProfile;

  @override
  List<Object?> get props => [updateProfile];
}

class UpdateProfileFetchFailure extends UpdateProfileState {
  UpdateProfileFetchFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  UpdateProfileCubit() : super(UpdateProfileInitial());
  final UserRepository _repository = UserRepository();

  Future<void> updateUserDetails({
    required String name,
    required String email,
    required String imageUrl,
  }) async {
    emit(UpdateProfileFetchProgress());
    try {
      final result = await _repository.updateProfile(name: name, profileImage: imageUrl, email: email);
      emit(UpdateProfileFetchSuccess(updateProfile: result));
    } on ApiException catch (e, st) {
      print('apns token error : $e $st');
      emit(UpdateProfileFetchFailure(errorMessage: e.errorMessageKey));
    }
  }
}
