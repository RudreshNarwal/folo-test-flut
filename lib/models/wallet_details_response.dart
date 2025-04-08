import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'wallet_details_response.g.dart';

@JsonSerializable()
class WalletDetailsResponse {
  WalletDetailsResponse({
    this.firstName = '',
    this.lastName = '',
    required this.accountNumber,
    required this.walletId,
    required this.status
  });

  factory WalletDetailsResponse.fromJson(Map<String, dynamic> json) =>
      _$WalletDetailsResponseFromJson(json);

  @JsonKey(name: Keys.firstName)
  final String firstName;

  @JsonKey(name: Keys.lastName)
  final String lastName;

  @JsonKey(name: Keys.accountNumber)
  final String accountNumber;

  @JsonKey(name: Keys.walletId)
  final int walletId;

  final String status;


  Map<String, dynamic> toJson() => _$WalletDetailsResponseToJson(this);
}