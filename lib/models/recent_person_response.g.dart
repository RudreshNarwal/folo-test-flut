// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_person_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecentPersonResponse _$RecentPersonResponseFromJson(
        Map<String, dynamic> json) =>
    RecentPersonResponse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      lastUsed: json['last_used'] as String,
    );

Map<String, dynamic> _$RecentPersonResponseToJson(
        RecentPersonResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone_number': instance.phoneNumber,
      'last_used': instance.lastUsed,
    };
