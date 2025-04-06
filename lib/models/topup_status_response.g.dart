// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topup_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopupStatusResponse _$TopupStatusResponseFromJson(Map<String, dynamic> json) =>
    TopupStatusResponse(
      topupId: (json['topupId'] as num).toInt(),
      externalUniqueId: json['externalUniqueId'] as String,
      status: json['status'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
      gateway: json['gateway'] as String,
      walletId: (json['walletId'] as num).toInt(),
      created: json['created'] as String,
      additionalFields: (json['additionalFields'] as List<dynamic>)
          .map((e) => AdditionalField.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TopupStatusResponseToJson(
        TopupStatusResponse instance) =>
    <String, dynamic>{
      'topupId': instance.topupId,
      'externalUniqueId': instance.externalUniqueId,
      'status': instance.status,
      'amount': instance.amount,
      'currency': instance.currency,
      'description': instance.description,
      'type': instance.type,
      'gateway': instance.gateway,
      'walletId': instance.walletId,
      'created': instance.created,
      'additionalFields': instance.additionalFields,
    };

AdditionalField _$AdditionalFieldFromJson(Map<String, dynamic> json) =>
    AdditionalField(
      id: json['id'] as String,
      value: json['value'] as String,
    );

Map<String, dynamic> _$AdditionalFieldToJson(AdditionalField instance) =>
    <String, dynamic>{
      'id': instance.id,
      'value': instance.value,
    };
