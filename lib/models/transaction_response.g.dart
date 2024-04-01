// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransactionResponse _$TransactionResponseFromJson(Map<String, dynamic> json) =>
    TransactionResponse(
      pkid: json['pkid'] as int,
      createdOn: DateTime.parse(json['created_on'] as String),
      type: json['type'] as String,
      isActive: json['is_active'] as bool? ?? false,
      status: json['status'] as String,
      amount: Helper.toInt(json['amount']),
      updatedOn: DateTime.parse(json['updated_on'] as String),
    );

Map<String, dynamic> _$TransactionResponseToJson(
        TransactionResponse instance) =>
    <String, dynamic>{
      'pkid': instance.pkid,
      'created_on': instance.createdOn.toIso8601String(),
      'updated_on': instance.updatedOn.toIso8601String(),
      'is_active': instance.isActive,
      'type': instance.type,
      'status': instance.status,
      'amount': instance.amount,
    };
