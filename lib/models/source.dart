import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'source.g.dart';

enum SourceType {
  @JsonValue(1)
  website,
  @JsonValue(2)
  document,
  @JsonValue(3)
  notion
}

@JsonSerializable()
class Source {
  Source({required this.id,  this.url='', this.name, this.isTrained = false, required this.sourceType});

  factory Source.fromJson(Map<String, dynamic> json) => _$SourceFromJson(json);

  final int id;
  final String url;
  final String? name;
  @JsonKey(name: Keys.isTrained)
  final bool isTrained;
  @JsonKey(name: Keys.sourceTypeId)
  final SourceType sourceType;

  Map<String, dynamic> toJson() => _$SourceToJson(this);
}
