import 'package:dio/dio.dart';
import '../config/endpoint.dart';
import '../models/api_exception.dart';
import '../models/beneficiary_response.dart';
import 'api_client.dart';

class BankService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<List<BeneficiaryResponse>> getBeneficiaries() async {
    try {
      final response = await _client.get(Endpoint.beneficiaries);
      final data = response.data as List;
      return data.map((e) => BeneficiaryResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<BeneficiaryResponse> addBeneficiary({
    required String accountHolderName,
    required String accountNumber,
    required String bankCode,
    required String branchCode,
    required String bankName,
    required String branchName,
    required String nickname,
  }) async {
    try {
      final response = await _client.post(
        Endpoint.beneficiaries,
        data: {
          'account_holder_name': accountHolderName,
          'account_number': accountNumber,
          'bank_code': bankCode,
          'branch_code': branchCode,
          'bank_name': bankName,
          'branch_name': branchName,
          'nickname': nickname,
        },
      );
      return BeneficiaryResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<void> removeBeneficiary(int beneficiaryId) async {
    try {
      await _client.delete(Endpoint.beneficiaryDetail.replaceAll(':id', beneficiaryId.toString()));
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<BeneficiaryResponse> updateBeneficiary({
    required int beneficiaryId,
    required String accountHolderName,
    required String accountNumber,
    required String bankCode,
    required String branchCode,
    required String bankName,
    required String branchName,
    required String nickname,
  }) async {
    try {
      final response = await _client.put(
        Endpoint.beneficiaryDetail.replaceAll(':id', beneficiaryId.toString()),
        data: {
          'account_holder_name': accountHolderName,
          'account_number': accountNumber,
          'bank_code': bankCode,
          'branch_code': branchCode,
          'bank_name': bankName,
          'branch_name': branchName,
          'nickname': nickname,
        },
      );
      return BeneficiaryResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
} 