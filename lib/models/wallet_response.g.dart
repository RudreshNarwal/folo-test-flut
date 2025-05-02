// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletResponse _$WalletResponseFromJson(Map<String, dynamic> json) =>
    WalletResponse(
      walletId: (json['wallet_id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      currency: json['currency'] as String,
      availableBalance: json['available_balance'] as String,
      currentBalance: json['current_balance'] as String,
      accountNumber: json['account_number'] as String?,
      hasMpin: json['has_mpin'] as bool? ?? false,
    );

Map<String, dynamic> _$WalletResponseToJson(WalletResponse instance) =>
    <String, dynamic>{
      'wallet_id': instance.walletId,
      'name': instance.name,
      'description': instance.description,
      'status': instance.status,
      'currency': instance.currency,
      'has_mpin': instance.hasMpin,
      'available_balance': instance.availableBalance,
      'current_balance': instance.currentBalance,
      'account_number': instance.accountNumber,
    };
