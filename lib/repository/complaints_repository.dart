import 'dart:io';

import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/api_endpoints.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/ward_model.dart';
import 'package:dio/dio.dart';

class ComplaintsRepository {
  Future<({List<ComplaintListModel> complaints, int total})> fetchComplaints({
    required String status,
    required String priority,
    required int departmentId,
    required String searchQuery,
    required int limit,
    required int wardId,
    required String date,
    required List<int> roomIds,

    int? offset = 0,
  }) async {
    try {
      final parameter = {'status': status, 'priority': priority, 'department_id': departmentId, 'search': searchQuery, 'date': date, 'ward_id': wardId, 'limit': limit, 'offset': offset};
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

      if (roomIds.isNotEmpty) {
        for (var i = 0; i < roomIds.length; i++) {
          parameter['room_ids[$i]'] = roomIds[i];
        }
      }
      final response = await Api.post(url: complaintsUrl, useAuthToken: true, parameter: parameter);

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

  Future<Map<String, dynamic>> updateComplaints({required String action, required int complaintId, String holdReason = '', String note = '', List<File>? proof}) async {
    try {
      final body = <String, dynamic>{'complaint_id': complaintId, 'action': action};

      if (holdReason.isNotEmpty) {
        body['hold_reason'] = holdReason;
      }

      if (note.isNotEmpty) {
        body['note'] = note;
      }

      if (proof != null && proof.isNotEmpty) {
        for (var i = 0; i < proof.length; i++) {
          body['proof[$i]'] = await MultipartFile.fromFile(
            proof[i].path,
            filename: proof[i].path.split('/').last,
          );
        }
      }
      final response = await Api.post(url: updateComplaintUrl, useAuthToken: true, parameter: body);

      if (response['error'] == true) {
        var message = response['message'] as String;

        if (response['errors'] is Map<String, dynamic>) {
          final errors = response['errors'] as Map<String, dynamic>;

          if (errors.isNotEmpty) {
            final first = errors.values.first;
            if (first is List && first.isNotEmpty) {
              message = first.first.toString();
            }
          }
        }

        throw ApiException(errorMessageKey: message);
      }

      return response['data'] as Map<String, dynamic>;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<({List<WardModel> wards, int total})> fetchWards({
    required int limit,

    int? offset = 0,
  }) async {
    try {
      final parameter = {'limit': limit, 'offset': offset};
      final response = await Api.get(url: wardsUrl, useAuthToken: true, queryParameters: parameter);

      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return (
        wards: (response['data'] as List).map((e) => WardModel.fromJson(e as Map<String, dynamic>)).toList(),
        total: response['total'] as int,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
