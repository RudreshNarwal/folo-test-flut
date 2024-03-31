import 'package:json_annotation/json_annotation.dart';

part 'grade_response.g.dart';

@JsonSerializable()
class GradeResponse {
  GradeResponse({required this.message, required this.grade, required this.riskClassification});

  factory GradeResponse.fromJson(Map<String, dynamic> json) => _$GradeResponseFromJson(json);

  final String grade;
  final String message;
  final String riskClassification;

  Map<String, dynamic> toJson() => _$GradeResponseToJson(this);
}
