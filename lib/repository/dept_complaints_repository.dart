import 'dart:io';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/department_model.dart';
import 'package:complain_management/model/message_model.dart';
import 'package:dio/dio.dart';

class DeptComplaintsRepository {
  Future<({ComplaintListModel complaints})> createComplaint({
    required int complaintDepartmentId,
    required int complaintWardId,
    required int complaintRoomId,
    required int complaintBedId,
    required String complainantName,
    required String complainantPhone,
    required String description,
    List<File>? images,
    File? videoUrl,
    File? audioUrl,
  }) async {
    try {
      final parameter = <String, dynamic>{
        'complaint_department_id': complaintDepartmentId,
        'complaint_ward_id': complaintWardId,
        'complaint_room_id': complaintRoomId,
        'complaint_bed_id': complaintBedId,
        'complainant_name': complainantName,
        'complainant_phone': complainantPhone,
        'description': description,
      };
      if (complaintRoomId == 0) {
        parameter.remove('complaint_room_id');
      }
      if (complaintBedId == 0) {
        parameter.remove('complaint_bed_id');
      }
      if (complainantPhone.isEmpty) {
        parameter.remove('complainant_phone');
      }
      if (images != null && images.isNotEmpty) {
        for (var i = 0; i < images.length; i++) {
          parameter['images[$i]'] = await MultipartFile.fromFile(
            images[i].path,
            filename: images[i].path.split('/').last,
          );
        }
      }
      if (videoUrl != null) {
        parameter['video'] = await MultipartFile.fromFile(
          videoUrl.path,
          filename: videoUrl.path.split('/').last,
        );
      }
      if (audioUrl != null) {
        parameter['audio'] = await MultipartFile.fromFile(
          audioUrl.path,
          filename: audioUrl.path.split('/').last,
        );
      }

      final response = await Api.post(
        url: createDepartmentComplaintUrl,
        parameter: parameter,
        useAuthToken: true,
      );

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return (complaints: ComplaintListModel.fromJson(response['data'] as Map<String, dynamic>));
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<({List<ComplaintListModel> complaints, int total})> fetchDepartmentComplaints({
    required String status,
    required String priority,
    required int departmentId,
    required int wardId,
    required List<int> roomIds,
    required String searchQuery,
    required String date,
    required int limit,
    required int complaintId,
    int? offset = 0,
  }) async {
    try {
      final parameter = {
        'status': status,
        'priority': priority,
        'department_id': departmentId,
        'search': searchQuery,
        'date': date,
        'ward_id': wardId,
        'limit': limit,
        'offset': offset,
        'id': complaintId,
      };
      if (searchQuery.isEmpty) {
        parameter.remove('search');
      }
      if (status.isEmpty) {
        parameter.remove('status');
      }
      if (priority.isEmpty) {
        parameter.remove('priority');
      }
      if (date.isEmpty) {
        parameter.remove('date');
      }
      if (departmentId == 0) {
        parameter.remove('department_id');
      }
      if (wardId == 0) {
        parameter.remove('ward_id');
      }
      if (complaintId == 0) {
        parameter.remove('id');
      }

      if (roomIds.isNotEmpty) {
        for (var i = 0; i < roomIds.length; i++) {
          parameter['room_ids[$i]'] = roomIds[i];
        }
      }
      final response = await Api.get(url: getDepartmentComplaintsUrl, useAuthToken: true, queryParameters: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return (
        complaints: (response['data'] as List).map((e) => ComplaintListModel.fromJson(e as Map<String, dynamic>)).toList(),
        total: response['total'] as int,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<({List<DepartmentModel> departments, int total})> fetchDepartments({
    required int limit,

    int? offset = 0,
  }) async {
    try {
      final parameter = {'limit': limit, 'offset': offset};
      final response = await Api.get(url: getDepartmentUrl, useAuthToken: true, queryParameters: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return (
        departments: (response['data'] as List).map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>)).toList(),
        total: response['total'] as int,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> closeDepartmentComplaints({
    required int complaintId,
  }) async {
    try {
      final parameter = {'complaint_id': complaintId};
      final response = await Api.post(url: closeDepartmentComplaintsUrl, useAuthToken: true, parameter: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> reopenDepartmentComplaints({
    required int complaintId,
  }) async {
    try {
      final parameter = {'complaint_id': complaintId};
      final response = await Api.post(url: reopenDepartmentComplaintsUrl, useAuthToken: true, parameter: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<MessageModel> sendMessages({
    required int complaintId,
    required String message,
  }) async {
    try {
      final parameter = {'complaint_id': complaintId, 'message': message};
      final response = await Api.post(url: sendMessagesUrl, useAuthToken: true, parameter: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return MessageModel.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<({List<MessageModel> messages, int total})> fetchMessages({
    required int complaintId,
    required int limit,
    int? offset = 0,
  }) async {
    try {
      final parameter = {'complaint_id': complaintId, 'limit': limit, 'offset': offset};
      final response = await Api.get(url: getMessagesUrl, useAuthToken: true, queryParameters: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      return (
        messages: (response['data'] as List).map((e) => MessageModel.fromJson(e as Map<String, dynamic>)).toList(),
        total: response['total'] as int,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
