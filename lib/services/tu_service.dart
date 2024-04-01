import 'dart:async';

import 'package:dio/dio.dart';
import 'package:folomoney/models/cr_response.dart';

import '../config/endpoint.dart';
import '../models/api_exception.dart';
import 'api_client.dart';

class TuService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<CrResponse> getCreditScore() async {
    try {
      final response = await _client.get(Endpoint.getCreditScore);
      final data = response.data as Map<String, dynamic>;
      return CrResponse.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
