// import 'package:complain_management/Api/api.dart';
// import 'package:complain_management/model/language_model.dart';
// import 'package:complain_management/repository/language_repository.dart';
// import 'package:equatable/equatable.dart';

// import 'package:flutter_bloc/flutter_bloc.dart';

// abstract class LanguageState extends Equatable {}

// class LanguageCubitInitial extends LanguageState {
//   @override
//   List<Object?> get props => [];
// }

// class LanguageCubitFetchProgress extends LanguageState {
//   @override
//   List<Object?> get props => [];
// }

// class LanguageCubitFetchSuccess extends LanguageState {
//   LanguageCubitFetchSuccess({required this.languageList});
//   final List<Language> languageList;

//   LanguageCubitFetchSuccess copyWith() {
//     return LanguageCubitFetchSuccess(languageList: languageList);
//   }

//   @override
//   List<Object?> get props => [languageList];
// }

// class LanguageCubitFetchFailure extends LanguageState {
//   LanguageCubitFetchFailure({required this.errorMessage});

//   final String errorMessage;
//   @override
//   List<Object?> get props => [errorMessage];
// }

// class LanguageCubit extends Cubit<LanguageState> {
//   LanguageCubit() : super(LanguageCubitInitial());
//   final LanguageRepository _repository = LanguageRepository();

//   Future<void> fetchLanguageCubit() async {
//     emit(LanguageCubitFetchProgress());
//     try {
//       final result = await _repository.getLanguageList();
//       emit(LanguageCubitFetchSuccess(languageList: result));
//     } on ApiException catch (e) {
//       emit(LanguageCubitFetchFailure(errorMessage: e.errorMessageKey));
//     } catch (e) {
//       emit(LanguageCubitFetchFailure(errorMessage: e.toString()));
//     }
//   }

//   List<Language> get languageList {
//     if (state is LanguageCubitFetchSuccess) {
//       return (state as LanguageCubitFetchSuccess).languageList;
//     }
//     return [];
//   }
// }
