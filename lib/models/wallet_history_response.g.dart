// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletHistoryResponse _$WalletHistoryResponseFromJson(
        Map<String, dynamic> json) =>
    WalletHistoryResponse(
      transactionId: json['transaction_id'] as String,
      transactionType: json['transaction_type'] as String,
      amount: Helper.toDouble(json['amount']),
      fee: Helper.toDouble(json['fee']),
      currency: json['currency'] as String,
      status: json['status'] as String,
      description: json['description'] as String? ?? '',
      createdAt: json['created_at'] as String,
      fromWalletId: json['from_wallet_id'] as String?,
      toWalletId: json['to_wallet_id'] as String?,
      deliverToPhone: json['deliver_to_phone'] as String?,
      gatewayTransactionId: json['gateway_transaction_id'] as String?,
      contactName: json['contact_name'] as String?,
      contactPhone: json['contact_phone'] as String?,
    );

Map<String, dynamic> _$WalletHistoryResponseToJson(
        WalletHistoryResponse instance) =>
    <String, dynamic>{
      'transaction_id': instance.transactionId,
      'transaction_type': instance.transactionType,
      'amount': instance.amount,
      'fee': instance.fee,
      'currency': instance.currency,
      'status': instance.status,
      'description': instance.description,
      'created_at': instance.createdAt,
      'from_wallet_id': instance.fromWalletId,
      'to_wallet_id': instance.toWalletId,
      'deliver_to_phone': instance.deliverToPhone,
      'gateway_transaction_id': instance.gatewayTransactionId,
      'contact_name': instance.contactName,
      'contact_phone': instance.contactPhone,
    };
