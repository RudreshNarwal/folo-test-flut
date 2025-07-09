import 'package:dio/dio.dart';
import 'package:folomoney/config/endpoint.dart';
import 'package:folomoney/models/api_exception.dart';
import 'package:folomoney/services/api_client.dart';

class BridgeService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  static Future<String> requestTosLink() async {
    try {
      final response = await _client.post(Endpoint.requestTosLink, data: {});
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        return data['url'] as String;
      } else {
        throw ApiException('Failed to get terms of service link');
      }
    } on DioException catch (e) {
      throw ApiException(e.message);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  static Future<Map<String, dynamic>?> checkInternationalCustomer() async {
    try {
      final response = await _client.get(Endpoint.internationalCustomer);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0] as Map<String, dynamic>;
        }
        return null;
      } else {
        throw ApiException('Failed to check customer status');
      }
    } on DioException catch (e) {
      throw ApiException(e.message);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  static Future<void> createInternationalCustomer() async {
    try {
      final response = await _client.post(
        '/api/v1/international-wallet/create-customer/',
        data: {},
      );
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException('Failed to create international customer');
      }
    } on DioException catch (e) {
      throw ApiException(e.message);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
} 