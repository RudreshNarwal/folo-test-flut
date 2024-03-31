// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tlo_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TloResponse _$TloResponseFromJson(Map<String, dynamic> json) => TloResponse(
      message: json['message'] as String,
      tol: Helper.toDouble(json['tol']),
      totalNpa: Helper.toDouble(json['totalNpa']),
      totalPa: Helper.toDouble(json['totalPa']),
    );

Map<String, dynamic> _$TloResponseToJson(TloResponse instance) =>
    <String, dynamic>{
      'tol': instance.tol,
      'message': instance.message,
      'totalPa': instance.totalPa,
      'totalNpa': instance.totalNpa,
    };
