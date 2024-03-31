import 'package:folomoney/utilities/helper.dart';
import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'plan_response.g.dart';

@JsonSerializable()
class PlanResponse {
  PlanResponse(
      {required this.id,
      required this.durationDays,
      required this.createdOn,
      required this.price,
      this.isActive = false,
      required this.module,
      required this.type,
      required this.updatedOn,
      required this.name});

  factory PlanResponse.fromJson(Map<String, dynamic> json) => _$PlanResponseFromJson(json);

  final int id;
  @JsonKey(name: Keys.createdOn)
  final DateTime createdOn;
  @JsonKey(name: Keys.updatedOn)
  final DateTime updatedOn;
  @JsonKey(name: Keys.isActive)
  final bool isActive;
  final String name;
  final String type;
  final String module;
  @JsonKey(name: Keys.durationDays)
  final int durationDays;
  @JsonKey(fromJson: Helper.toInt)
  final int price;

  Map<String, dynamic> toJson() => _$PlanResponseToJson(this);
}
