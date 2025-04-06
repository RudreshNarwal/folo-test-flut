// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_response_old.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransactionResponseOld _$TransactionResponseOldFromJson(
        Map<String, dynamic> json) =>
    TransactionResponseOld(
      pkid: (json['pkid'] as num).toInt(),
      createdOn: DateTime.parse(json['created_on'] as String),
      type: json['type'] as String,
      isActive: json['is_active'] as bool? ?? false,
      status: json['status'] as String,
      amount: Helper.toInt(json['amount']),
      updatedOn: DateTime.parse(json['updated_on'] as String),
    );

Map<String, dynamic> _$TransactionResponseOldToJson(
        TransactionResponseOld instance) =>
    <String, dynamic>{
      'pkid': instance.pkid,
      'created_on': instance.createdOn.toIso8601String(),
      'updated_on': instance.updatedOn.toIso8601String(),
      'is_active': instance.isActive,
      'type': instance.type,
      'status': instance.status,
      'amount': instance.amount,
    };
