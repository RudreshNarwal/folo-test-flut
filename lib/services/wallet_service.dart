import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:folomoney/models/transaction_response.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/top_up_response.dart';
import '../models/topup_status_response.dart';
import '../models/wallet_details_response.dart';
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
      return data.map((e) => TransactionResponse.fromJson(e)).toList() ;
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


}
