import 'dart:async';

import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/source.dart';
import 'api_client.dart';

class SourceService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<void> addSource({required Map<String, dynamic> data, FormData? formData}) async {
    try {
      await _client.post(Endpoint.sources, data: data.isNotEmpty ? data : formData);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<List<Source>> getSources() async {
    try {
      final res = await _client.get(Endpoint.sources);
      final results = res.data[Keys.results] as List;
      return results.map((e) => Source.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
