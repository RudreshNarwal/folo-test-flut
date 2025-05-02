import 'package:json_annotation/json_annotation.dart';

part 'contact_wallet_response.g.dart';

@JsonSerializable()
class ContactWalletResponse {
  final Contact contact;
  @JsonKey(name: 'has_wallet')
  final bool hasWallet;
  @JsonKey(name: 'wallet_id')
  final String walletId;

  ContactWalletResponse({
    required this.contact,
    required this.hasWallet,
    this.walletId = '',
  });

  factory ContactWalletResponse.fromJson(Map<String, dynamic> json) =>
      _$ContactWalletResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ContactWalletResponseToJson(this);
}

@JsonSerializable()
class Contact {
  final int id;
  final String name;
  @JsonKey(name: 'phone_number')
  final String phoneNumber;
  @JsonKey(name: 'last_used')
  final String lastUsed;

  Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.lastUsed,
  });

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);

  Map<String, dynamic> toJson() => _$ContactToJson(this);
} 