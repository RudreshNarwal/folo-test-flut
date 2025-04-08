// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_details_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletDetailsResponse _$WalletDetailsResponseFromJson(
        Map<String, dynamic> json) =>
    WalletDetailsResponse(
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      accountNumber: json['account_number'] as String,
      walletId: (json['wallet_id'] as num).toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$WalletDetailsResponseToJson(
        WalletDetailsResponse instance) =>
    <String, dynamic>{
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'account_number': instance.accountNumber,
      'wallet_id': instance.walletId,
      'status': instance.status,
    };
