import 'package:json_annotation/json_annotation.dart';

part 'occupation_response.g.dart';

@JsonSerializable()
class OccupationResponse {
  final int id;
  final String name;
  final String code;

  OccupationResponse({required this.id, required this.name, required this.code});

  factory OccupationResponse.fromJson(Map<String, dynamic> json) => _$OccupationResponseFromJson(json);
  Map<String, dynamic> toJson() => _$OccupationResponseToJson(this);
} 