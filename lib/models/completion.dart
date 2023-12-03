import 'package:json_annotation/json_annotation.dart';


part 'completion.g.dart';

enum CompletionType {
  @JsonValue('string')
  string,
  @JsonValue('list')
  list,
  @JsonValue('map')
  map
}

@JsonSerializable()
class Completion {
  Completion({required this.data, required this.type});

  factory Completion.fromJson(Map<String, dynamic> json) => _$CompletionFromJson(json);

  final dynamic data;
  final CompletionType type;

  Map<String, dynamic> toJson() => _$CompletionToJson(this);

  @override
  String toString() {
    return 'Completion{data: $data, type: $type}';
  }
}
