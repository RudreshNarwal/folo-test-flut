import 'package:folomoney/utilities/helper.dart';
import 'package:json_annotation/json_annotation.dart';

part 'transaction_response.g.dart';

@JsonSerializable()
class TransactionResponse {
  TransactionResponse({
    required this.paymentId,
    required this.status,
    required this.amount,
    required this.currency,
    this.createdAt = '',
    this.description = '',
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) => _$TransactionResponseFromJson(json);

  @JsonKey(name: 'payment_id')
  final int paymentId;

  final String status;

  @JsonKey(fromJson: Helper.toDouble)
  final double amount;

  final String currency;

  @JsonKey(name: 'created_at')
  final String createdAt;

  final String description;

  Map<String, dynamic> toJson() => _$TransactionResponseToJson(this);
}
