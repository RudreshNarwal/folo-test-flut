import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../models/api_exception.dart';
import 'api_client.dart';

class WalletService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<void> createWallet() async {
    try {
      await _client.post(Endpoint.createWallet);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
} 