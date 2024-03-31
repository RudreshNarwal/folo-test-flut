// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cr_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CrResponse _$CrResponseFromJson(Map<String, dynamic> json) => CrResponse(
      updatedOn: DateTime.parse(json['updated_on'] as String),
      isRegistered: json['is_registered'] as bool,
      hasActiveSubscription: json['has_active_subscription'] as bool,
      tlo_response: json['tlo_response'] == null
          ? null
          : TloResponse.fromJson(json['tlo_response'] as Map<String, dynamic>),
      gradeResponse: json['grade_response'] == null
          ? null
          : GradeResponse.fromJson(
              json['grade_response'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CrResponseToJson(CrResponse instance) =>
    <String, dynamic>{
      'updated_on': instance.updatedOn.toIso8601String(),
      'is_registered': instance.isRegistered,
      'has_active_subscription': instance.hasActiveSubscription,
      'grade_response': instance.gradeResponse,
      'tlo_response': instance.tlo_response,
    };
