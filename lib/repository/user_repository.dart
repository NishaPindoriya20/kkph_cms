import 'dart:io';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/userModel.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:dio/dio.dart' as dio;

class UserRepository {
  Future<({Map<String, dynamic> userData, String jwtToken})> signUser({
    required String email,
    required String password,
  }) async {
    try {
      final body = {
        'email': email.trim(),
        'password': password.trim(),
        'device_type': Platform.isAndroid ? 'android' : 'ios',
        'fcm_token': await UiUtils.getFcmToken(),
      };

      final response = await Api.post(url: loginUrl, parameter: body, useAuthToken: false);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return (jwtToken: response['token'] as String, userData: response['data'] as Map<String, dynamic>);
    } catch (e, st) {
      print('apns token error : $e $st');
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> signOutUser() async {
    try {
      final response = await Api.post(url: logoutUrl, useAuthToken: true, parameter: {});

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<UserModel> getUserProfile() async {
    try {
      final response = await Api.get(url: getProfileUrl, useAuthToken: true);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return UserModel.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (e, st) {
      print('get user profile error : $e $st ');
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
    required String profileImage,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        'email': email,
      };
      final file = File(profileImage);
      if (await file.exists()) {
        body['profile_image'] = await dio.MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last, //contentType: http_parser.MediaType('image', 'jpeg' , 'jpg')
        );
      }

      final response = await Api.post(
        url: updateProfileUrl,
        parameter: body,
        useAuthToken: true,
      );

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'].toString());
      }

      return UserModel.fromJson(response['data'] as Map<String, dynamic>? ?? {});
    } on ApiException catch (e, st) {
      print('apns token error repo : $e $st');
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
    required String newConfirmPassword,
  }) async {
    try {
      final body = {'current_password': oldPassword, 'new_password': newPassword, 'new_password_confirmation': newConfirmPassword};

      final response = await Api.post(url: updatePasswordUrl, useAuthToken: true, parameter: body);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> sendResetPasswordLink({required String email}) async {
    try {
      final body = <String, dynamic>{'email': email};

      final response = await Api.post(url: sendResetPasswordLinkUrl, useAuthToken: false, parameter: body);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
    } on ApiException catch (e, st) {
      print('apns token error : $e $st');
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
