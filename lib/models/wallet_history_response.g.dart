// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankBeneficiaryInfo _$BankBeneficiaryInfoFromJson(Map<String, dynamic> json) =>
    BankBeneficiaryInfo(
      id: (json['id'] as num).toInt(),
      accountHolderName: json['account_holder_name'] as String,
      accountNumber: json['account_number'] as String,
      bankName: json['bank_name'] as String,
      branchName: json['branch_name'] as String,
      nickname: json['nickname'] as String,
    );

Map<String, dynamic> _$BankBeneficiaryInfoToJson(
        BankBeneficiaryInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'account_holder_name': instance.accountHolderName,
      'account_number': instance.accountNumber,
      'bank_name': instance.bankName,
      'branch_name': instance.branchName,
      'nickname': instance.nickname,
    };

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
      bankBeneficiaryInfo: json['bank_beneficiary_info'] == null
          ? null
          : BankBeneficiaryInfo.fromJson(
              json['bank_beneficiary_info'] as Map<String, dynamic>),
      transactionDirection: json['transaction_direction'] as String?,
      otherPartyInfo: json['other_party_info'],
      reference: json['reference'] as String?,
      transactionCategory: json['transaction_category'] as String,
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
      'reference': instance.reference,
      'description': instance.description,
      'created_at': instance.createdAt,
      'from_wallet_id': instance.fromWalletId,
      'to_wallet_id': instance.toWalletId,
      'deliver_to_phone': instance.deliverToPhone,
      'gateway_transaction_id': instance.gatewayTransactionId,
      'contact_name': instance.contactName,
      'contact_phone': instance.contactPhone,
      'bank_beneficiary_info': instance.bankBeneficiaryInfo,
      'transaction_direction': instance.transactionDirection,
      'other_party_info': instance.otherPartyInfo,
      'transaction_category': instance.transactionCategory,
    };
