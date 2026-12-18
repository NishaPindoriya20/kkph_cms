import 'dart:developer';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/public_config_model.dart';

class PublicConfigRepository {
  Future<PublicConfigModel> fetchPublicConfig() async {
    try {
      final response = await Api.get(url: publicConfigUrl);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return PublicConfigModel.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
