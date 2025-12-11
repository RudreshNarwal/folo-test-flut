import 'package:dio/dio.dart';
import '../config/endpoint.dart';
import '../models/api_exception.dart';
import '../models/contact_wallet_response.dart';
import '../models/recent_person_response.dart';
import '../models/person_history_response.dart';
import 'api_client.dart';

class PersonService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<List<RecentPersonResponse>> getRecentPersons() async {
    try {
      final response = await _client.get(Endpoint.recentContacts);

      final data = response.data as List;
      return data.map((e) => RecentPersonResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<ContactWalletResponse> checkContactWallet({
    required String phoneNumber,
    required String name,
  }) async {
    try {
      final response = await _client.post(
        Endpoint.checkContactWallet,
        data: {
          'phone_number': phoneNumber,
          'name': name,
        },
      );
      return ContactWalletResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to check contact wallet: $e');
    }
  }

  Future<PersonHistoryResponse> fetchPersonHistory({
    required int contactId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final response = await _client.get(
        '${Endpoint.contactsBase}/$contactId/history/?page=$page&page_size=$pageSize',
      );

      // Handle case where API returns an empty array []
      if (response.data is List && (response.data as List).isEmpty) {
        // Return empty response object
        return PersonHistoryResponse(
          count: 0,
          next: null,
          previous: null,
          results: [],
        );
      }

      return PersonHistoryResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch contact history: $e');
    }
  }
}
