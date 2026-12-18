import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/language_model.dart';

class LanguageRepository {
  Future<List<Language>> getLanguageList() async {
    final params = <String, dynamic>{};
    try {
      final result = await Api.get(url: languageListUrl, queryParameters: params);
      if (result['error'] as bool) {
        throw ApiException(errorMessageKey: result['message'] as String);
      }
      return (result['data'] as List).map((e) => Language.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
