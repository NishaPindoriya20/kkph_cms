import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/analytics_model.dart';

class AnalyticsRepository {
  Future<AnalyticsModel> getComplaintAnalytics() async {
    try {
      final response = await Api.get(url: analyticsUrl, useAuthToken: true);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return AnalyticsModel.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
