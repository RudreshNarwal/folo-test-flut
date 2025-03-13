import 'package:json_annotation/json_annotation.dart';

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
  });

  factory WalletResponse.fromJson(Map<String, dynamic> json) => _$WalletResponseFromJson(json);

  @JsonKey(name: 'wallet_id')
  final int walletId;
  
  final String name;
  
  final String description;
  
  final String status;
  
  final String currency;
  
  @JsonKey(name: 'available_balance')
  final String availableBalance;
  
  @JsonKey(name: 'current_balance')
  final String currentBalance;

  Map<String, dynamic> toJson() => _$WalletResponseToJson(this);
}