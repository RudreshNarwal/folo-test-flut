import 'package:dio/dio.dart';
import 'package:folomoney/config/endpoint.dart';
import 'package:folomoney/models/api_exception.dart';
import 'package:folomoney/models/country_response.dart';
import 'package:folomoney/models/occupation_response.dart';
import 'package:folomoney/models/state_response.dart';
import 'package:folomoney/services/api_client.dart';

class MasterService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<List<CountryResponse>> getCountries() async {
    try {
      final response = await _client.get(Endpoint.countries);
      if (response.statusCode == 200) {
        final data = response.data as List;
        return data.map((e) => CountryResponse.fromJson(e)).toList();
      } else {
        throw ApiException('Failed to fetch countries: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Unknown error');
    } catch (e) {
      throw ApiException('Unexpected error: $e');
    }
  }

  Future<List<StateResponse>> getStates(int countryId, {String? search}) async {
    try {
      final response = await _client.get(
        '${Endpoint.states}?country_id=$countryId&search=${search ?? ''}',
      );
      final data = response.data as List;
      return data.map((e) => StateResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<List<OccupationResponse>> getOccupations({String? search}) async {
    try {
      final response = await _client.get(
        '${Endpoint.occupations}?search=${search ?? ''}',
      );
      final data = response.data as List;
      return data.map((e) => OccupationResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
} 