import 'package:json_annotation/json_annotation.dart';
import 'package:folomoney/models/country_response.dart';

part 'state_response.g.dart';

@JsonSerializable()
class StateResponse {
  final int id;
  final String name;
  final String code;
  final CountryResponse country;

  StateResponse({
    required this.id,
    required this.name,
    required this.code,
    required this.country,
  });

  factory StateResponse.fromJson(Map<String, dynamic> json) => _$StateResponseFromJson(json);
  Map<String, dynamic> toJson() => _$StateResponseToJson(this);
} 