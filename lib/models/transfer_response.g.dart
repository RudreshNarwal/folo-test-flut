// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransferResponse _$TransferResponseFromJson(Map<String, dynamic> json) =>
    TransferResponse(
      message: json['message'] as String,
      transactionId: json['transaction_id'] as String,
      status: json['status'] as String,
      amount: (json['amount'] as num?)?.toDouble(),
      fee: (json['fee'] as num?)?.toDouble(),
      withdrawalId: (json['withdrawal_id'] as num?)?.toInt(),
      fromWallet: (json['from_wallet'] as num?)?.toInt(),
      toWallet: (json['to_wallet'] as num?)?.toInt(),
      contactName: json['contact_name'] as String?,
      contactPhone: json['contact_phone'] as String?,
      transferType: json['transfer_type'] as String?,
      beneficiary: json['beneficiary'] == null
          ? null
          : BeneficiaryInfo.fromJson(
              json['beneficiary'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TransferResponseToJson(TransferResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'transaction_id': instance.transactionId,
      'status': instance.status,
      'amount': instance.amount,
      'fee': instance.fee,
      'withdrawal_id': instance.withdrawalId,
      'from_wallet': instance.fromWallet,
      'to_wallet': instance.toWallet,
      'contact_name': instance.contactName,
      'contact_phone': instance.contactPhone,
      'transfer_type': instance.transferType,
      'beneficiary': instance.beneficiary,
    };

BeneficiaryInfo _$BeneficiaryInfoFromJson(Map<String, dynamic> json) =>
    BeneficiaryInfo(
      accountHolderName: json['account_holder_name'] as String,
      accountNumber: json['account_number'] as String,
      bankName: json['bank_name'] as String,
      nickname: json['nickname'] as String,
    );

Map<String, dynamic> _$BeneficiaryInfoToJson(BeneficiaryInfo instance) =>
    <String, dynamic>{
      'account_holder_name': instance.accountHolderName,
      'account_number': instance.accountNumber,
      'bank_name': instance.bankName,
      'nickname': instance.nickname,
    };
