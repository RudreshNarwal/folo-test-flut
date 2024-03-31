import 'package:folomoney/models/grade_response.dart';
import 'package:folomoney/models/tlo_response.dart';
import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'cr_response.g.dart';

@JsonSerializable()
class CrResponse {
  CrResponse({required this.updatedOn, required this.isRegistered, required this.hasActiveSubscription, this.tlo_response, this.gradeResponse});

  factory CrResponse.fromJson(Map<String, dynamic> json) => _$CrResponseFromJson(json);

  @JsonKey(name: Keys.updatedOn)
  final DateTime updatedOn;
  @JsonKey(name: Keys.isRegistered)
  final bool isRegistered;
  @JsonKey(name: Keys.hasActiveSubscription)
  final bool hasActiveSubscription;
  @JsonKey(name: Keys.gradeResponse)
  final GradeResponse? gradeResponse;
  @JsonKey(name: Keys.tlo_response)
  final TloResponse? tlo_response;

  Map<String, dynamic> toJson() => _$CrResponseToJson(this);
}
