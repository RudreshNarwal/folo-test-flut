import 'package:dio/dio.dart';
import '../config/endpoint.dart';
import '../models/api_exception.dart';
import '../models/recent_person_response.dart';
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
} 