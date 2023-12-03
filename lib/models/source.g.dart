// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Source _$SourceFromJson(Map<String, dynamic> json) => Source(
      id: json['id'] as int,
      url: json['url'] as String? ?? '',
      name: json['name'] as String?,
      isTrained: json['is_trained'] as bool? ?? false,
      sourceType: $enumDecode(_$SourceTypeEnumMap, json['source_type_id']),
    );

Map<String, dynamic> _$SourceToJson(Source instance) => <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'name': instance.name,
      'is_trained': instance.isTrained,
      'source_type_id': _$SourceTypeEnumMap[instance.sourceType]!,
    };

const _$SourceTypeEnumMap = {
  SourceType.website: 1,
  SourceType.document: 2,
  SourceType.notion: 3,
};
