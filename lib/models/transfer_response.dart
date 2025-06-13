import 'package:folomoney/config/keys.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:folomoney/models/beneficiary_response.dart';

part 'transfer_response.g.dart';

@JsonSerializable()
class TransferResponse {
  final String message;
  @JsonKey(name: Keys.transaction_id)
  final String transactionId;
  final String status;
  final double? amount;
  final double? fee;
  @JsonKey(name: Keys.withdrawalId)
  final int? withdrawalId;
  @JsonKey(name: Keys.fromWallet)
  final int? fromWallet;
  @JsonKey(name: Keys.toWallet)
  final int? toWallet;
  @JsonKey(name: Keys.contactName)
  final String? contactName;
  @JsonKey(name: Keys.contactPhone)
  final String? contactPhone;
  @JsonKey(name: Keys.transferType)
  final String? transferType;
  @JsonKey(name: Keys.beneficiary)
  final BeneficiaryInfo? beneficiary;

  TransferResponse({
    required this.message,
    required this.transactionId,
    required this.status,
    this.amount,
    this.fee,
    this.withdrawalId,
    this.fromWallet,
    this.toWallet,
    this.contactName,
    this.contactPhone,
    this.transferType,
    this.beneficiary,
  });

  factory TransferResponse.fromJson(Map<String, dynamic> json) => _$TransferResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TransferResponseToJson(this);
}

@JsonSerializable()
class BeneficiaryInfo {
  @JsonKey(name: Keys.accountHolderName)
  final String accountHolderName;
  @JsonKey(name: Keys.accountNumber)
  final String accountNumber;
  @JsonKey(name: Keys.bankName)
  final String bankName;
  @JsonKey(name: Keys.nickname)
  final String nickname;

  BeneficiaryInfo({
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankName,
    required this.nickname,
  });

  factory BeneficiaryInfo.fromJson(Map<String, dynamic> json) => _$BeneficiaryInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BeneficiaryInfoToJson(this);
} 