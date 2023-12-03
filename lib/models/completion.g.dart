// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'completion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Completion _$CompletionFromJson(Map<String, dynamic> json) => Completion(
      data: json['data'],
      type: $enumDecode(_$CompletionTypeEnumMap, json['type']),
    );

Map<String, dynamic> _$CompletionToJson(Completion instance) =>
    <String, dynamic>{
      'data': instance.data,
      'type': _$CompletionTypeEnumMap[instance.type]!,
    };

const _$CompletionTypeEnumMap = {
  CompletionType.string: 'string',
  CompletionType.list: 'list',
  CompletionType.map: 'map',
};
