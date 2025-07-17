import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:folomoney/models/transaction_response.dart';
import 'package:folomoney/models/paginated_wallet_history_response.dart';
import 'package:folomoney/models/transaction_status_response.dart';
import 'package:folomoney/models/transfer_response.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/top_up_response.dart';
import '../models/topup_status_response.dart';
import '../models/wallet_details_response.dart';
import '../models/wallet_history_response.dart';
import '../models/wallet_response.dart';
import '../utilities/preferences.dart';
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

  Future<WalletResponse> getWallet() async {
    try {
      final response = await _client.get(Endpoint.myWallet);
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.wallet, jsonEncode(data));
      return WalletResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TopUpResponse> addMoney(Map<String, dynamic> data) async {
    try {
      final response = await _client.post(Endpoint.topUp, data: data);
      return TopUpResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TopupStatusResponse> getTopUpStatus({required int walletId, required int paymentId}) async {
    try {
      final response = await _client.get(Endpoint.topUpStatus.replaceAll(':walletId', walletId.toString()).replaceAll(':paymentId', paymentId.toString()));
      return TopupStatusResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<List<TransactionResponse>> getTopUpHistory() async {
    try {
      final response = await _client.get(Endpoint.topUpHistory);
      final data = response.data['results'] as List;
      return data.map((e) => TransactionResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<WalletDetailsResponse> getWalletDetails(int walletId) async {
    try {
      final response = await _client.get('${Endpoint.walletDetails}?wallet_id=$walletId');
      return WalletDetailsResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<double> getWithdrawalFee({required double amount, required String withdrawalType}) async {
    try {
      String url;
      String typeQueryParam;

      if (withdrawalType == 'PESALINK') {
        url = Endpoint.bankFee;
        typeQueryParam = 'transfer_type=$withdrawalType';
      } else {
        url = Endpoint.withdrawalFee;
        typeQueryParam = 'withdrawal_type=$withdrawalType';
      }

      final response = await _client.get(
        '$url?amount=${amount.toInt()}&$typeQueryParam',
      );
      return double.parse(response.data['fee_amount']);
    } on DioException {
      return 0.0;
    }
  }

  Future<void> updateMpin({required String newMpin, required String confirmMpin}) async {
    try {
      await _client.post(Endpoint.updateMpin, data: {'new_mpin': newMpin, 'confirm_mpin': confirmMpin});
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<List<WalletHistoryResponse>> getTransferHistory({
    int page = 1, 
    int pageSize = 40
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };
      
      final response = await _client.get(
        Endpoint.transferHistory,
        queryParameters: queryParams,
      );
      
      final data = response.data['results'] as List;
      return data.map((e) => WalletHistoryResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TransferResponse> walletToBankTransfer({
    required int beneficiaryId,
    required double amount,
    required String transferType,
    required String description,
    required String reference,
    required String mpin,
  }) async {
    try {
      final response = await _client.post(
        Endpoint.walletToBankTransfer,
        data: {
          'beneficiary_id': beneficiaryId,
          'amount': amount,
          'transfer_type': transferType,
          'description': description,
          'reference': reference,
          'mpin': mpin,
        },
      );
      return TransferResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TransferResponse> walletToWalletTransfer({
    required int toWalletId,
    required double amount,
    required String description,
    required String mpin,
  }) async {
    try {
      final response = await _client.post(
        Endpoint.walletToWalletTransfer,
        data: {
          'to_wallet_id': toWalletId,
          'amount': amount,
          'description': description,
          'mpin': mpin,
        },
      );
      return TransferResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TransferResponse> walletToMpesaTransfer({
    required double amount,
    required String phoneNumber,
    required String mpin,
    required String contactName,
    required String description,
  }) async {
    try {
      final response = await _client.post(
        Endpoint.walletToMpesaTransfer,
        data: {
          'amount': amount.toString(),
          'phone_number': phoneNumber,
          'mpin': mpin,
          'contact_name': contactName,
          'description': description,
        },
      );
      return TransferResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TransactionStatusResponse> getTransactionStatus({required String transactionId}) async {
    try {
      final response = await _client.get(
        Endpoint.transactionStatus.replaceAll(':transaction_id', transactionId),
      );
      return TransactionStatusResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<PaginatedWalletHistoryResponse> getWalletHistory({
    int page = 1,
    int pageSize = 40,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };
      
      final response = await _client.get(
        Endpoint.walletHistory,
        queryParameters: queryParams,
      );
      
      return PaginatedWalletHistoryResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
