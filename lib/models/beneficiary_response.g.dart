// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'beneficiary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BeneficiaryResponse _$BeneficiaryResponseFromJson(Map<String, dynamic> json) =>
    BeneficiaryResponse(
      id: (json['id'] as num?)?.toInt(),
      accountHolderName: json['account_holder_name'] as String,
      accountNumber: json['account_number'] as String,
      bankCode: json['bank_code'] as String,
      branchCode: json['branch_code'] as String,
      bankName: json['bank_name'] as String,
      branchName: json['branch_name'] as String,
      nickname: json['nickname'] as String,
      isActive: json['ia_active'] as bool?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      lastUsed: json['last_used'] as String?,
    );

Map<String, dynamic> _$BeneficiaryResponseToJson(
        BeneficiaryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'account_holder_name': instance.accountHolderName,
      'account_number': instance.accountNumber,
      'bank_code': instance.bankCode,
      'branch_code': instance.branchCode,
      'bank_name': instance.bankName,
      'branch_name': instance.branchName,
      'nickname': instance.nickname,
      'ia_active': instance.isActive,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'last_used': instance.lastUsed,
    };
