import 'dart:convert';
import 'dart:io';
import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

enum AppLocalizationStatus { initial, loading, success, failure }

class AppLocalizationState extends Equatable {
  const AppLocalizationState({
    this.languageCode = 'en',
    this.isRTL = false,
    this.version = '',
    this.status = AppLocalizationStatus.initial,
    this.localizedValues = const {},
    this.isLanguageSelected = false,
  });
  final String languageCode;
  final bool isRTL;
  final String version;
  final AppLocalizationStatus status;
  final Map<String, String> localizedValues;
  final bool isLanguageSelected;

  AppLocalizationState copyWith({String? languageCode, bool? isRTL, String? version, AppLocalizationStatus? status, Map<String, String>? localizedValues, bool? isLanguageSelected}) {
    return AppLocalizationState(
      languageCode: languageCode ?? this.languageCode,
      isRTL: isRTL ?? this.isRTL,
      version: version ?? this.version,
      status: status ?? this.status,
      localizedValues: localizedValues ?? this.localizedValues,
      isLanguageSelected: isLanguageSelected ?? this.isLanguageSelected,
    );
  }

  @override
  List<Object?> get props => [languageCode, isRTL, version, status, localizedValues, isLanguageSelected];
}

class AppLocalizationCubit extends HydratedCubit<AppLocalizationState> {
  AppLocalizationCubit() : super(const AppLocalizationState()) {
    loadInitialLanguage();
  }

  // --- PUBLIC METHODS ---
  /// Call this when the user clicks the "Confirm" button on the language screen
  void completeLanguageSelection() {
    emit(state.copyWith(isLanguageSelected: true));
  }

  Future<void> loadInitialLanguage() async {
    await _processLanguage(state.languageCode);
  }

  Future<void> changeLanguage(String languageCode) async {
    await _processLanguage(languageCode);
  }

  String tr(String key) => state.localizedValues[key] ?? key;

  // --- CORE LOGIC ---

  Future<void> _processLanguage(String langCode) async {
    emit(state.copyWith(status: AppLocalizationStatus.loading));
    try {
      // 1. Fetch version and file path from server
      final languageVersionResponse = await _fetchLanguageVersion(langCode);
      final serverVersion = languageVersionResponse['version'] as String;
      final serverFilePath = languageVersionResponse['filePath'] as String;
      print('locale: $languageVersionResponse $serverFilePath ${languageVersionResponse['version']}');
      print("lang version: $serverVersion ${languageVersionResponse['version']}");
      Map<String, String> localizedValues;

      // 2. Check if we have a valid cached file
      final file = await _getLanguageFile(langCode);

      if (serverVersion == state.version && await file.exists()) {
        // Load from local file system
        print('Load from local file system');
        final jsonString = await file.readAsString();
        localizedValues = _parseJson(jsonString);
      } else {
        // Download fresh from server
        print('Download fresh from server');
        final fetchData = await _fetchLanguageData(serverFilePath);
        localizedValues = fetchData.languageData;

        // Save to File System for future offline use
        await _saveLanguageToFile(localizedValues, langCode);
      }

      emit(state.copyWith(languageCode: langCode, version: serverVersion, localizedValues: localizedValues, isRTL: langCode == 'en', status: AppLocalizationStatus.success));
    } catch (e, stackTrace) {
      print('ERROR => $e');
      print(stackTrace);

      final localizedValue = await _loadFromAsset();

      print('Fallback to local asset');

      emit(
        state.copyWith(
          languageCode: langCode,
          status: AppLocalizationStatus.failure,
          localizedValues: localizedValue,
        ),
      );
    }
  }

  @override
  AppLocalizationState? fromJson(Map<String, dynamic> json) {
    return AppLocalizationState(
      languageCode: json['languageCode'] as String? ?? 'en',
      version: json['version'] as String? ?? '',
      isRTL: json['isRTL'] as bool? ?? false,
      isLanguageSelected: json['isLanguageSelected'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic>? toJson(AppLocalizationState state) {
    return {'languageCode': state.languageCode, 'version': state.version, 'isRTL': state.isRTL, 'isLanguageSelected': state.isLanguageSelected};
  }

  // --- PRIVATE HELPERS ---

  Map<String, String> _parseJson(String jsonString) {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<Map<String, dynamic>> _fetchLanguageVersion(String languageCode) async {
    final body = <String, dynamic>{
      'code': languageCode,
    };

    final response = await Api.get(url: getLanguageVersionUrl, queryParameters: body);
    final responseData = response['data'] as Map<String, dynamic>;

    return {'version': responseData['version'].toString(), 'filePath': responseData['filePath']};
  }

  Future<({bool isRTL, Map<String, String> languageData})> _fetchLanguageData(String filePath) async {
    final response = await Api.get(url: filePath, queryParameters: {});
    final data = response is String ? jsonDecode(response.toString()) as Map<String, dynamic> : response;

    final languageData = data.map((key, value) => MapEntry(key, value.toString()));
    return (isRTL: false, languageData: languageData);
  }

  Future<void> _saveLanguageToFile(Map<String, String> data, String locale) async {
    final file = await _getLanguageFile(locale);
    await file.writeAsString(jsonEncode(data));
  }

  Future<File> _getLanguageFile(String locale) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$locale.json');
  }

  Future<Map<String, String>> _loadFromAsset() async {
    try {
      final jsonString = await rootBundle.loadString('assets/languages/en.json');
      return _parseJson(jsonString);
    } catch (e) {
      return const {};
    }
  }
}
