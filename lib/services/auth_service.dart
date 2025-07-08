import 'dart:async';
import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../utilities/preferences.dart';
import 'api_client.dart';

class AuthService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);


  Future<bool> sendOtp({required String mobile, required String countryCode}) async {
    try {
      final response = await _client.post(Endpoint.sendOtp, data: {Keys.mobile: mobile, Keys.countryCode: countryCode});
      await Preferences.setBool(Keys.isRegistered, response.data[Keys.isRegistered]);
      await Preferences.setString(Keys.mobile, mobile);
      await Preferences.setString(Keys.countryCode, countryCode);
      return response.data[Keys.isRegistered];
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
  
  Future<Map<String, dynamic>> verifyOtp({required String otp}) async {
    try {
      final response = await _client.post(Endpoint.verifyOtp, data: {Keys.mobile: Preferences.getString(Keys.mobile), Keys.otp: otp});
      await Preferences.setString(Keys.token, response.data['jwt']);
      return response.data;
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
