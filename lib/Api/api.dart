import 'dart:developer';
import 'dart:io';

import 'package:complain_management/widgets/account_deactive_dialog.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';
import 'package:complain_management/widgets/session_expired_dialog.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  ApiException({required this.errorMessageKey, this.type = CustomErrorType.generalError});

  String errorMessageKey;
  CustomErrorType type;

  @override
  String toString() => errorMessageKey;
}

// ignore: avoid_classes_with_only_static_members
class Api {
  static Map<String, dynamic> headers() {
    final token = SessionManager.token;

    if (token == null || token.isEmpty) return {};
    if (kDebugMode) {
      print('token is $token');
    }
    return {'Authorization': 'Bearer $token'};
  }

  //
  static Future<Map<String, dynamic>> post({required String url, required Map<String, dynamic> parameter, required bool useAuthToken}) async {
    try {
      final dio = Dio();
      final formData = FormData.fromMap(parameter, ListFormat.multiCompatible);
      final response = await dio.post<Map<String, dynamic>>(
        url,
        data: formData,
        options: useAuthToken ? Options(headers: headers()) : null,
      );
      return Map.from(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        throw ApiException(errorMessageKey: 'internalServerError');
      }
      if (e.response?.statusCode == 401) {
        showSessionExpiredDialog();
        throw ApiException(errorMessageKey: 'sessionExpired');
      }
      if (e.response?.statusCode == 403) {
        showDeactivatedDialog();

        throw ApiException(errorMessageKey: 'accountDeactivated');
      }
      throw ApiException(
        errorMessageKey: e.error is SocketException ? 'noInternetFound' : 'somethingWentWrong',
        type: e.error is SocketException ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw ApiException(errorMessageKey: 'somethingWentWrong');
    }
  }

  static Future<Map<String, dynamic>> get({required String url, Map<String, dynamic>? queryParameters, bool useAuthToken = false}) async {
    try {
      final dio = Dio();

      final response = await dio.get<Map<String, dynamic>>(
        url,
        queryParameters: queryParameters,
        options: useAuthToken ? Options(headers: headers()) : null,
      );

      return Map.from(response.data!);
    } on DioException catch (e, st) {
      log('error $e $st');

      if (e.response?.statusCode == 500) {
        throw ApiException(errorMessageKey: 'internalServerError');
      }
      if (e.response?.statusCode == 401) {
        showSessionExpiredDialog();
        throw ApiException(errorMessageKey: 'sessionExpired');
      }
      if (e.response?.statusCode == 403) {
        showDeactivatedDialog();

        throw ApiException(errorMessageKey: 'accountDeactivated');
      }
      log('throwing exception ${e.response}');
      throw ApiException(
        errorMessageKey: e.error is SocketException ? 'noInternetFound' : 'somethingWentWrong',
        type: e.error is SocketException ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw ApiException(errorMessageKey: 'somethingWentWrong');
    }
  }

  static Future<Map<String, dynamic>> delete({required String url, Map<String, dynamic>? data, bool useAuthToken = false}) async {
    try {
      final dio = Dio();

      final response = await dio.delete<Map<String, dynamic>>(
        url,
        data: data != null ? FormData.fromMap(data) : null,
        options: useAuthToken ? Options(headers: headers()) : null,
      );

      return Map.from(response.data ?? {});
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        throw ApiException(errorMessageKey: 'internalServerError');
      }
      if (e.response?.statusCode == 401) {
        //throw ApiException(errorMessageKey: 'alreadyLoggedIn');
      }
      throw ApiException(
        errorMessageKey: e.error is SocketException ? 'noInternetFound' : 'somethingWentWrong',
        type: e.error is SocketException ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw ApiException(errorMessageKey: 'somethingWentWrong');
    }
  }

  static Future<Map<String, dynamic>> put({required String url, required Map<String, dynamic> parameter, bool useAuthToken = false}) async {
    try {
      final dio = Dio();
      final formData = FormData.fromMap(parameter, ListFormat.multiCompatible);

      final response = await dio.put<Map<String, dynamic>>(
        url,
        data: formData,
        options: useAuthToken ? Options(headers: headers()) : null,
      );

      return Map.from(response.data ?? {});
    } on DioException catch (e, st) {
      log('error $e $st');

      if (e.response?.statusCode == 500) {
        throw ApiException(errorMessageKey: 'internalServerError');
      }

      throw ApiException(
        errorMessageKey: e.error is SocketException ? 'noInternetFound' : 'somethingWentWrong',
        type: e.error is SocketException ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw ApiException(errorMessageKey: 'somethingWentWrong');
    }
  }

  static Future<void> download({
    required String url,
    required CancelToken cancelToken,
    required String savePath,
    required Function(double) onProgress,
    Map<String, dynamic>? queryParameters,
    bool useAuthToken = false,
  }) async {
    try {
      final dio = Dio();
      await dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        options: useAuthToken ? Options(headers: headers()) : null,
        queryParameters: queryParameters,
        onReceiveProgress: (count, total) {
          if (total != -1) {
            onProgress((count / total) * 100);
          }
        },
      );
    } on DioException catch (e) {


      throw ApiException(errorMessageKey: e.error is SocketException ? 'noInternetFound' : 'somethingWentWrong');
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw ApiException(errorMessageKey: 'somethingWentWrong');
    }
  }
}
