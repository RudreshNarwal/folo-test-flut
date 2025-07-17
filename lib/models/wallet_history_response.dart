import 'package:json_annotation/json_annotation.dart';
import 'package:folomoney/utilities/helper.dart';

import '../config/keys.dart';

part 'wallet_history_response.g.dart';

@JsonSerializable()
class BankBeneficiaryInfo {
  BankBeneficiaryInfo({
    required this.id,
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankName,
    required this.branchName,
    required this.nickname,
  });

  factory BankBeneficiaryInfo.fromJson(Map<String, dynamic> json) =>
      _$BankBeneficiaryInfoFromJson(json);

  final int id;

  @JsonKey(name: 'account_holder_name')
  final String accountHolderName;

  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'bank_name')
  final String bankName;

  @JsonKey(name: 'branch_name')
  final String branchName;

  final String nickname;

  Map<String, dynamic> toJson() => _$BankBeneficiaryInfoToJson(this);
}

@JsonSerializable()
class WalletHistoryResponse {
  WalletHistoryResponse({
    required this.transactionId,
    required this.transactionType,
    required this.amount,
    required this.fee,
    required this.currency,
    required this.status,
    this.description = '',
    required this.createdAt,
    this.fromWalletId,
    this.toWalletId,
    this.deliverToPhone,
    this.gatewayTransactionId,
    this.contactName,
    this.contactPhone,
    this.bankBeneficiaryInfo,
    this.transactionDirection,
    this.otherPartyInfo,
    this.reference,
    required this.transactionCategory,
  });

  factory WalletHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$WalletHistoryResponseFromJson(json);

  @JsonKey(name: Keys.transaction_id)
  final String transactionId;

  @JsonKey(name: 'transaction_type')
  final String transactionType;

  @JsonKey(fromJson: Helper.toDouble)
  final double amount;

  @JsonKey(fromJson: Helper.toDouble)
  final double fee;

  final String currency;

  final String status;

  final String? reference;

  final String description;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'from_wallet_id')
  final String? fromWalletId;

  @JsonKey(name: 'to_wallet_id')
  final String? toWalletId;

  @JsonKey(name: 'deliver_to_phone')
  final String? deliverToPhone;

  @JsonKey(name: 'gateway_transaction_id')
  final String? gatewayTransactionId;

  @JsonKey(name: 'contact_name')
  final String? contactName;

  @JsonKey(name: 'contact_phone')
  final String? contactPhone;

  @JsonKey(name: 'bank_beneficiary_info')
  final BankBeneficiaryInfo? bankBeneficiaryInfo;

  @JsonKey(name: 'transaction_direction')
  final String? transactionDirection;

  @JsonKey(name: 'other_party_info')
  final dynamic otherPartyInfo;

  @JsonKey(name: 'transaction_category')
  final String transactionCategory;

  Map<String, dynamic> toJson() => _$WalletHistoryResponseToJson(this);
}