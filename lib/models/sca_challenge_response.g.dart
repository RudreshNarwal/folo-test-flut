// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sca_challenge_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScaChallengeData _$ScaChallengeDataFromJson(Map<String, dynamic> json) =>
    ScaChallengeData(
      requiresSca: json['requires_sca'] as bool,
      intentId: json['intent_id'] as String,
      scaType: json['sca_type'] as String,
      header: json['header'] as String,
    );

Map<String, dynamic> _$ScaChallengeDataToJson(ScaChallengeData instance) =>
    <String, dynamic>{
      'requires_sca': instance.requiresSca,
      'intent_id': instance.intentId,
      'sca_type': instance.scaType,
      'header': instance.header,
    };

ScaErrorResponse _$ScaErrorResponseFromJson(Map<String, dynamic> json) =>
    ScaErrorResponse(
      error: json['error'] as String,
      scaChallenge: ScaChallengeData.fromJson(
          json['sca_challenge'] as Map<String, dynamic>),
      transactionId: json['transaction_id'] as String,
      message: json['message'] as String,
    );

Map<String, dynamic> _$ScaErrorResponseToJson(ScaErrorResponse instance) =>
    <String, dynamic>{
      'error': instance.error,
      'sca_challenge': instance.scaChallenge,
      'transaction_id': instance.transactionId,
      'message': instance.message,
    };

ScaJwtUpgradeResponse _$ScaJwtUpgradeResponseFromJson(
        Map<String, dynamic> json) =>
    ScaJwtUpgradeResponse(
      message: json['message'] as String,
      upgradedJwt: json['upgraded_jwt'] as String,
      sessionId: json['session_id'] as String,
      expiresAt: json['expires_at'] as String,
    );

Map<String, dynamic> _$ScaJwtUpgradeResponseToJson(
        ScaJwtUpgradeResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'upgraded_jwt': instance.upgradedJwt,
      'session_id': instance.sessionId,
      'expires_at': instance.expiresAt,
    };
