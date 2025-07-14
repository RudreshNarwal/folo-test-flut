// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressResponse _$AddressResponseFromJson(Map<String, dynamic> json) =>
    AddressResponse(
      addressType: json['address_type'] as String,
      city: json['city'] as String,
      country: json['country'] as String,
      line1: json['line1'] as String,
      line2: json['line2'] as String? ?? '',
      state: json['state'] as String,
      code: json['code'] as String?,
      countryMaster: (json['country_master'] as num?)?.toInt(),
      stateMaster: (json['state_master'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AddressResponseToJson(AddressResponse instance) =>
    <String, dynamic>{
      'address_type': instance.addressType,
      'city': instance.city,
      'country': instance.country,
      'line1': instance.line1,
      'line2': instance.line2,
      'state': instance.state,
      'code': instance.code,
      'country_master': instance.countryMaster,
      'state_master': instance.stateMaster,
    };
