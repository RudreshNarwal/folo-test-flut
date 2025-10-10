import 'package:dio/dio.dart';

import '../config/keys.dart';
import '../utilities/preferences.dart';

class ApiClient {
  Dio init({required String baseUrl}) {
    final dio = Dio();
    dio.options.baseUrl = baseUrl;
    final interceptors = [AppInterceptor(), LogInterceptor(requestBody: true, responseBody: true)];
    dio.interceptors.addAll(interceptors);
    dio.options.receiveTimeout = const Duration(seconds: 60);
    return dio;
  }
}

class AppInterceptor extends QueuedInterceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      //Auth Token
      final token = Preferences.getString(Keys.token);
      if (token.isNotEmpty) {
        options.headers.addAll({'Authorization': 'Bearer $token'});
      }
    } catch (_) {}
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null && err.response!.statusCode == 403) {
      // Check if it's an SCA challenge - if so, DON'T remove token
      final data = err.response?.data;
      final isScaChallenge = data != null && 
                            data is Map<String, dynamic> && 
                            data['error'] == 'SCA challenge required';
      
      if (!isScaChallenge) {
        // Only remove token for actual auth failures
        try {
          Preferences.remove(Keys.token);
        } on Exception {
          // do nothing
        }
      }
    }
    handler.next(err);
  }
}
