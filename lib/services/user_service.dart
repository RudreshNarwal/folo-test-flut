import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/user.dart';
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
      final response = await _client.post(Endpoint.register, data: userData);
      final data = (response.data as Map<String, dynamic>)['user'];
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

}
