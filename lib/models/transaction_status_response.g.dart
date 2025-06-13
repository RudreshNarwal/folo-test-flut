// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransactionStatusResponse _$TransactionStatusResponseFromJson(
        Map<String, dynamic> json) =>
    TransactionStatusResponse(
      status: json['status'] as String,
      data: json['data'] == null
          ? null
          : TransactionDetails.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TransactionStatusResponseToJson(
        TransactionStatusResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'data': instance.data,
    };

TransactionDetails _$TransactionDetailsFromJson(Map<String, dynamic> json) =>
    TransactionDetails(
      transactionId: json['transaction_id'] as String,
      externalUniqueId: json['external_unique_id'] as String?,
      type: json['type'] as String,
      amount: json['amount'] as String,
      fee: json['fee'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      description: json['description'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      fromWalletId: json['from_wallet_id'] as String?,
      toWalletId: json['to_wallet_id'] as String?,
      errorInfo: json['error_info'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$TransactionDetailsToJson(TransactionDetails instance) =>
    <String, dynamic>{
      'transaction_id': instance.transactionId,
      'external_unique_id': instance.externalUniqueId,
      'type': instance.type,
      'amount': instance.amount,
      'fee': instance.fee,
      'currency': instance.currency,
      'status': instance.status,
      'description': instance.description,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'from_wallet_id': instance.fromWalletId,
      'to_wallet_id': instance.toWalletId,
      'error_info': instance.errorInfo,
    };
