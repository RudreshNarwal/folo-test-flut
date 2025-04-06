// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanResponse _$PlanResponseFromJson(Map<String, dynamic> json) => PlanResponse(
      id: (json['id'] as num).toInt(),
      durationDays: (json['duration_days'] as num).toInt(),
      createdOn: DateTime.parse(json['created_on'] as String),
      price: Helper.toInt(json['price']),
      isActive: json['is_active'] as bool? ?? false,
      module: json['module'] as String,
      type: json['type'] as String,
      updatedOn: DateTime.parse(json['updated_on'] as String),
      name: json['name'] as String,
    );

Map<String, dynamic> _$PlanResponseToJson(PlanResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_on': instance.createdOn.toIso8601String(),
      'updated_on': instance.updatedOn.toIso8601String(),
      'is_active': instance.isActive,
      'name': instance.name,
      'type': instance.type,
      'module': instance.module,
      'duration_days': instance.durationDays,
      'price': instance.price,
    };
