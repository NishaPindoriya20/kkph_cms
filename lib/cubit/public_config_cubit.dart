import 'package:complain_management/Api/api.dart';
import 'package:complain_management/model/language_model.dart';
import 'package:complain_management/model/public_config_model.dart';
import 'package:complain_management/repository/language_repository.dart';
import 'package:complain_management/repository/public_config_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class PublicConfigState extends Equatable {}

class PublicConfigInitial extends PublicConfigState {
  @override
  List<Object?> get props => [];
}

class PublicConfigFetchProgress extends PublicConfigState {
  @override
  List<Object?> get props => [];
}

class PublicConfigFetchSuccess extends PublicConfigState {
  PublicConfigFetchSuccess({required this.publicConfigData, required this.languageList});

  final PublicConfigModel publicConfigData;
  final List<Language> languageList;

  @override
  List<Object?> get props => [publicConfigData, languageList];
}

class PublicConfigFetchFailure extends PublicConfigState {
  PublicConfigFetchFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class PublicConfigCubit extends Cubit<PublicConfigState> {
  PublicConfigCubit() : super(PublicConfigInitial());

  final PublicConfigRepository _repository = PublicConfigRepository();
  final LanguageRepository _langRepository = LanguageRepository();

  Future<void> fetchPublicConfigDetails() async {
    emit(PublicConfigFetchProgress());
    try {
      final result = await _repository.fetchPublicConfig();
      final languageList = await _langRepository.getLanguageList();

      emit(PublicConfigFetchSuccess(publicConfigData: result, languageList: languageList));
    } on ApiException catch (e) {
      emit(PublicConfigFetchFailure(errorMessage: e.errorMessageKey));
    } catch (e) {
      emit(PublicConfigFetchFailure(errorMessage: e.toString()));
    }
  }

  bool isAppUnderMaintenance() {
    if (state is! PublicConfigFetchSuccess) return false;

    final successState = state as PublicConfigFetchSuccess;

    return successState.publicConfigData.androidMaintenanceMode;
  }

  bool isForceUpdateAvailable() {
    if (state is! PublicConfigFetchSuccess) return false;

    final successState = state as PublicConfigFetchSuccess;

    return successState.publicConfigData.androidForceUpdateEnable;
  }

  String getAppVersion() {
    if (state is! PublicConfigFetchSuccess) return '';

    final successState = state as PublicConfigFetchSuccess;

    return successState.publicConfigData.androidAppVersion;
  }

  String getPlaystoreAppUrl() {
    if (state is! PublicConfigFetchSuccess) return '';

    final successState = state as PublicConfigFetchSuccess;

    return successState.publicConfigData.androidPlayStoreUrl;
  }
  List<Language> get languageList {
    if (state is PublicConfigFetchSuccess) {
      return (state as PublicConfigFetchSuccess).languageList;
    }

    return [];
  }
}
