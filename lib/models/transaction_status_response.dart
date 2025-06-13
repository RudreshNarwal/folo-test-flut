import 'package:folomoney/config/keys.dart';
import 'package:json_annotation/json_annotation.dart';

part 'transaction_status_response.g.dart';

@JsonSerializable()
class TransactionStatusResponse {
  final String status;
  final TransactionDetails? data;

  TransactionStatusResponse({required this.status, this.data});

  factory TransactionStatusResponse.fromJson(Map<String, dynamic> json) => _$TransactionStatusResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionStatusResponseToJson(this);
}

@JsonSerializable()
class TransactionDetails {
  @JsonKey(name: Keys.transaction_id)
  final String transactionId;
  @JsonKey(name: Keys.externalUniqueId)
  final String? externalUniqueId;
  final String type;
  final String amount;
  final String fee;
  final String currency;
  final String status;
  final String description;
  @JsonKey(name: Keys.createdAt)
  final String createdAt;
  @JsonKey(name: Keys.updatedAt)
  final String updatedAt;
  @JsonKey(name: Keys.fromWalletId)
  final String? fromWalletId;
  @JsonKey(name: Keys.toWalletId)
  final String? toWalletId;
  @JsonKey(name: Keys.errorInfo)
  final Map<String, dynamic>? errorInfo;

  TransactionDetails({
    required this.transactionId,
    this.externalUniqueId,
    required this.type,
    required this.amount,
    required this.fee,
    required this.currency,
    required this.status,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.fromWalletId,
    this.toWalletId,
    this.errorInfo,
  });

  factory TransactionDetails.fromJson(Map<String, dynamic> json) => _$TransactionDetailsFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionDetailsToJson(this);
} 