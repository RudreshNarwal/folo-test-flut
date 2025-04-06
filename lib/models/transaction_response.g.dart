// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransactionResponse _$TransactionResponseFromJson(Map<String, dynamic> json) =>
    TransactionResponse(
      paymentId: (json['payment_id'] as num).toInt(),
      status: json['status'] as String,
      amount: Helper.toDouble(json['amount']),
      currency: json['currency'] as String,
      createdAt: json['created_at'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );

Map<String, dynamic> _$TransactionResponseToJson(
        TransactionResponse instance) =>
    <String, dynamic>{
      'payment_id': instance.paymentId,
      'status': instance.status,
      'amount': instance.amount,
      'currency': instance.currency,
      'created_at': instance.createdAt,
      'description': instance.description,
    };
