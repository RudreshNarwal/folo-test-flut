// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grade_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GradeResponse _$GradeResponseFromJson(Map<String, dynamic> json) =>
    GradeResponse(
      message: json['message'] as String,
      grade: json['grade'] as String,
      riskClassification: json['riskClassification'] as String,
    );

Map<String, dynamic> _$GradeResponseToJson(GradeResponse instance) =>
    <String, dynamic>{
      'grade': instance.grade,
      'message': instance.message,
      'riskClassification': instance.riskClassification,
    };
