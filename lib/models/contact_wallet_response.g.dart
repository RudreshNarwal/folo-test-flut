// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_wallet_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactWalletResponse _$ContactWalletResponseFromJson(
        Map<String, dynamic> json) =>
    ContactWalletResponse(
      contact: Contact.fromJson(json['contact'] as Map<String, dynamic>),
      hasWallet: json['has_wallet'] as bool,
      walletId: json['wallet_id'] as String? ?? '',
    );

Map<String, dynamic> _$ContactWalletResponseToJson(
        ContactWalletResponse instance) =>
    <String, dynamic>{
      'contact': instance.contact,
      'has_wallet': instance.hasWallet,
      'wallet_id': instance.walletId,
    };

Contact _$ContactFromJson(Map<String, dynamic> json) => Contact(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      lastUsed: json['last_used'] as String,
    );

Map<String, dynamic> _$ContactToJson(Contact instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone_number': instance.phoneNumber,
      'last_used': instance.lastUsed,
    };
