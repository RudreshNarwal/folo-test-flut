import 'package:folomoney/utilities/helper.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tlo_response.g.dart';

@JsonSerializable()
class TloResponse {
  TloResponse({required this.message, required this.tol, required this.totalNpa, required this.totalPa});

  factory TloResponse.fromJson(Map<String, dynamic> json) => _$TloResponseFromJson(json);

  @JsonKey(fromJson: Helper.toDouble)
  final double tol;
  final String message;
  @JsonKey(fromJson: Helper.toDouble)
  final double totalPa;
  @JsonKey(fromJson: Helper.toDouble)
  final double totalNpa;

  Map<String, dynamic> toJson() => _$TloResponseToJson(this);
}
