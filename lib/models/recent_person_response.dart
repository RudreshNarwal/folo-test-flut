import 'package:json_annotation/json_annotation.dart';


part 'recent_person_response.g.dart';

@JsonSerializable()
class RecentPersonResponse {
  RecentPersonResponse({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.lastUsed,
  });

  factory RecentPersonResponse.fromJson(Map<String, dynamic> json) =>
      _$RecentPersonResponseFromJson(json);

  final int id;

  final String name;

  @JsonKey(name: 'phone_number')
  final String phoneNumber;

  @JsonKey(name: 'last_used')
  final String lastUsed;

  Map<String, dynamic> toJson() => _$RecentPersonResponseToJson(this);
}

extension RecentPersonResponseExtension on RecentPersonResponse {
  String get initials {
    if (name.isEmpty) return '';
    return name.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(2).join().toUpperCase();
  }
}