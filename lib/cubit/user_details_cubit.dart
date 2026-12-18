import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/userModel.dart';
import 'package:complain_management/repository/user_repository.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

abstract class UserDetailsState extends Equatable {}

class UserDetailsInitial extends UserDetailsState {
  @override
  List<Object?> get props => [];
}

class UserDetailsFetchProgress extends UserDetailsState {
  @override
  List<Object?> get props => [];
}

class UserDetailsFetchSuccess extends UserDetailsState {
  UserDetailsFetchSuccess({required this.userDetail, this.isLocallyUpdated = false});

  final UserModel userDetail;
  final bool isLocallyUpdated;

  UserDetailsFetchSuccess copyWith({UserModel? newUserDetails, bool? isLocallyUpdated}) {
    return UserDetailsFetchSuccess(userDetail: newUserDetails ?? userDetail, isLocallyUpdated: isLocallyUpdated ?? this.isLocallyUpdated);
  }

  @override
  List<Object?> get props => [userDetail, isLocallyUpdated];
}

class UserDetailsFetchFailure extends UserDetailsState {
  UserDetailsFetchFailure({required this.errorMessage});

  final String errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class UserDetailsCubit extends Cubit<UserDetailsState> {
  UserDetailsCubit() : super(UserDetailsInitial());
  final UserRepository _repository = UserRepository();

  Future<void> fetchUserDetails() async {
    emit(UserDetailsFetchProgress());
    try {
      final result = await _repository.getUserProfile();

      emit(UserDetailsFetchSuccess(userDetail: result));
    } on ApiException catch (e) {
      emit(UserDetailsFetchFailure(errorMessage: e.errorMessageKey));
    }
  }

  void updateProfile({required UserModel newUserDetails}) {
    if (state is UserDetailsFetchSuccess) {
      final currentUser = state as UserDetailsFetchSuccess;

      emit(currentUser.copyWith(newUserDetails: newUserDetails, isLocallyUpdated: true));
    }
  }

  bool isTechnicalUser() {
    if (state is UserDetailsFetchSuccess) {
      final currentUser = state as UserDetailsFetchSuccess;
      return currentUser.userDetail.isTechnician;
    }
    return false;
  }

  bool canComplain() {
    if (state is UserDetailsFetchSuccess) {
      final currentUser = state as UserDetailsFetchSuccess;
      return currentUser.userDetail.canComplain;
    }
    return false;
  }

  bool isSuperAdmin() {
    if (state is UserDetailsFetchSuccess) {
      final currentUser = state as UserDetailsFetchSuccess;
      return currentUser.userDetail.isSuperAdmin;
    }
    return false;
  }

  String getUserName() {
    if (state is UserDetailsFetchSuccess) {
      final currentUser = state as UserDetailsFetchSuccess;
      return currentUser.userDetail.name;
    }
    return '';
  }
}
