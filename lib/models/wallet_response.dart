import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'wallet_response.g.dart';

@JsonSerializable()
class WalletResponse {
  WalletResponse({
    required this.walletId,
    required this.name,
    required this.description,
    required this.status,
    required this.currency,
    required this.availableBalance,
    required this.currentBalance,
    required this.accountNumber,
    this.hasMpin = false
  });

  factory WalletResponse.fromJson(Map<String, dynamic> json) => _$WalletResponseFromJson(json);

  @JsonKey(name: Keys.walletId)
  final int walletId;
  
  final String name;
  
  final String description;
  
  final String status;
  
  final String currency;

  @JsonKey(name: Keys.hasMpin)
  final bool hasMpin;
  
  @JsonKey(name: Keys.availableBalance)
  final String availableBalance;
  
  @JsonKey(name: Keys.currentBalance)
  final String currentBalance;

  @JsonKey(name: Keys.accountNumber)
  final String? accountNumber;


  Map<String, dynamic> toJson() => _$WalletResponseToJson(this);
}