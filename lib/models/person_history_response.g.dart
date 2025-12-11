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
      transactionId: json['transaction_id'] as String,
      transactionType: json['transaction_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      currency: json['currency'] as String,
      status: $enumDecode(_$TransactionStatusEnumMap, json['status']),
      description: json['description'] as String?,
      createdAt: json['created_at'] as String,
      fromWalletId: json['from_wallet_id'] as String?,
      toWalletId: json['to_wallet_id'] as String?,
      contactName: json['contact_name'] as String?,
      contactPhone: json['contact_phone'] as String?,
      deliverToPhone: json['deliver_to_phone'] as String?,
      gatewayTransactionId: json['gateway_transaction_id'] as String?,
      bank_beneficiary_info:
          json['bank_beneficiary_info'] as Map<String, dynamic>?,
      reference: json['reference'] as String?,
      transactionDirection: json['transaction_direction'] as String,
      otherPartyInfo: json['other_party_info'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$TransactionHistoryToJson(TransactionHistory instance) =>
    <String, dynamic>{
      'transaction_id': instance.transactionId,
      'transaction_type': instance.transactionType,
      'amount': instance.amount,
      'fee': instance.fee,
      'currency': instance.currency,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'description': instance.description,
      'created_at': instance.createdAt,
      'from_wallet_id': instance.fromWalletId,
      'to_wallet_id': instance.toWalletId,
      'contact_name': instance.contactName,
      'contact_phone': instance.contactPhone,
      'deliver_to_phone': instance.deliverToPhone,
      'gateway_transaction_id': instance.gatewayTransactionId,
      'bank_beneficiary_info': instance.bank_beneficiary_info,
      'reference': instance.reference,
      'transaction_direction': instance.transactionDirection,
      'other_party_info': instance.otherPartyInfo,
    };

const _$TransactionStatusEnumMap = {
  TransactionStatus.successful: 'SUCCESSFUL',
  TransactionStatus.pending: 'PENDING',
  TransactionStatus.failed: 'FAILED',
  TransactionStatus.expired: 'EXPIRED',
  TransactionStatus.unknown: 'UNKNOWN',
};
