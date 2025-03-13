// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_up_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopUpResponse _$TopUpResponseFromJson(Map<String, dynamic> json) =>
    TopUpResponse(
      message: json['message'] as String,
      transaction: TransactionResponse.fromJson(
          json['transaction'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TopUpResponseToJson(TopUpResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'transaction': instance.transaction,
    };
