import 'dart:async';

import 'package:dio/dio.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/models/plan_response.dart';
import 'package:folomoney/models/plan_response.dart';
import 'package:folomoney/models/transaction_response.dart';

import '../config/endpoint.dart';
import '../models/api_exception.dart';
import 'api_client.dart';

class PaymentService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<List<TransactionResponse>> getPaymentHistory() async {
    try {
      final response = await _client.get(Endpoint.getPaymentHistory);
      final data = response.data as List;
      return data.map((e) => TransactionResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<List<PlanResponse>> getPaymentPlans() async {
    try {
      final response = await _client.get(Endpoint.getPaymentPlans);
      final data = response.data as List;
      return data.map((e) => PlanResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<int> initiateTransaction({required Map<String, dynamic> paymentData}) async {
    try {
      final res= await _client.post(Endpoint.initiateTransaction, data: paymentData);
      return res.data[Keys.transaction_id];
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<TransactionResponse> getPaymentStatus({required int id}) async {
    try {
      final response = await _client.get(Endpoint.getPaymentStatus.replaceAll(':id', id.toString()));
      return TransactionResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

}
