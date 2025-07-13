// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'occupation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OccupationResponse _$OccupationResponseFromJson(Map<String, dynamic> json) =>
    OccupationResponse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$OccupationResponseToJson(OccupationResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
    };
