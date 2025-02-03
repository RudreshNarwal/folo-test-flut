import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/user.dart';
import '../utilities/get_folo.dart';
import '../utilities/preferences.dart';
import 'api_client.dart';

class UserService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<User> me() async {
    try {
      final response = await _client.get(Endpoint.me);
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<User> register({required Map<String, dynamic> userData}) async {
    try {
      final response = await _client.post(Endpoint.registerUser, data: userData);
      final data = (response.data as Map<String, dynamic>)['user'];
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<User> update({required Map<String, dynamic> userData}) async {
    try {
      final response = await _client.patch(Endpoint.updateUser.replaceAll(':id', GetFolo.user().pkid.toString()), data: userData);
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<String> documentUpload({required Map<String, dynamic> userData}) async {
    try {
      final response = await _client.post(Endpoint.userDocumentUpload, data: userData);
      final url = (response.data as Map<String, dynamic>)['data']['signed_s3_url'];
      return url;
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future finaliseRegistrationWithDtb() async {
    try {
      await _client.post(Endpoint.finaliseRegistrationWithDtb, data: {});
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<void> analyzeId() async {
    try {
      await _client.post(Endpoint.analyzeNationalId);
      me();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
