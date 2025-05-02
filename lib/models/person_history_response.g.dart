// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonHistoryResponse _$PersonHistoryResponseFromJson(
        Map<String, dynamic> json) =>
    PersonHistoryResponse(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map((e) => TransactionHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PersonHistoryResponseToJson(
        PersonHistoryResponse instance) =>
    <String, dynamic>{
      'count': instance.count,
      'next': instance.next,
      'previous': instance.previous,
      'results': instance.results,
    };

TransactionHistory _$TransactionHistoryFromJson(Map<String, dynamic> json) =>
    TransactionHistory(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      transactionType: json['transaction_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: $enumDecode(_$TransactionStatusEnumMap, json['status']),
      fromWalletId: json['from_wallet_id'] as String,
      toWalletId: json['to_wallet_id'] as String,
      contactName: json['contact_name'] as String?,
      contactPhone: json['contact_phone'] as String?,
      description: json['description'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$TransactionHistoryToJson(TransactionHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transaction_id': instance.transactionId,
      'transaction_type': instance.transactionType,
      'amount': instance.amount,
      'currency': instance.currency,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'from_wallet_id': instance.fromWalletId,
      'to_wallet_id': instance.toWalletId,
      'contact_name': instance.contactName,
      'contact_phone': instance.contactPhone,
      'description': instance.description,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

const _$TransactionStatusEnumMap = {
  TransactionStatus.completed: 'COMPLETED',
  TransactionStatus.pending: 'PENDING',
  TransactionStatus.failed: 'FAILED',
  TransactionStatus.unknown: 'UNKNOWN',
};
