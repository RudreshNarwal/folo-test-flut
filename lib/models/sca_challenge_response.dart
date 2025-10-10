import 'package:json_annotation/json_annotation.dart';
import 'package:folomoney/config/keys.dart';

part 'sca_challenge_response.g.dart';

@JsonSerializable()
class ScaChallengeData {
  @JsonKey(name: Keys.requiresSca)
  final bool requiresSca;
  
  @JsonKey(name: Keys.intentId)
  final String intentId;
  
  @JsonKey(name: Keys.scaType)
  final String scaType;
  
  final String header;

  ScaChallengeData({
    required this.requiresSca,
    required this.intentId,
    required this.scaType,
    required this.header,
  });

  factory ScaChallengeData.fromJson(Map<String, dynamic> json) =>
      _$ScaChallengeDataFromJson(json);
  Map<String, dynamic> toJson() => _$ScaChallengeDataToJson(this);
}

@JsonSerializable()
class ScaErrorResponse {
  final String error;
  
  @JsonKey(name: Keys.scaChallenge)
  final ScaChallengeData scaChallenge;
  
  @JsonKey(name: Keys.transaction_id)
  final String transactionId;
  
  final String message;

  ScaErrorResponse({
    required this.error,
    required this.scaChallenge,
    required this.transactionId,
    required this.message,
  });

  factory ScaErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ScaErrorResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ScaErrorResponseToJson(this);
}

@JsonSerializable()
class ScaJwtUpgradeResponse {
  final String message;
  
  @JsonKey(name: Keys.upgradedJwt)
  final String upgradedJwt;
  
  @JsonKey(name: Keys.sessionId)
  final String sessionId;
  
  @JsonKey(name: Keys.expiresAt)
  final String expiresAt;

  ScaJwtUpgradeResponse({
    required this.message,
    required this.upgradedJwt,
    required this.sessionId,
    required this.expiresAt,
  });

  factory ScaJwtUpgradeResponse.fromJson(Map<String, dynamic> json) =>
      _$ScaJwtUpgradeResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ScaJwtUpgradeResponseToJson(this);
}
