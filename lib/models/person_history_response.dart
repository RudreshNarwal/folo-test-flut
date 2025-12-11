import 'package:json_annotation/json_annotation.dart';

part 'person_history_response.g.dart';

@JsonSerializable()
class PersonHistoryResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<TransactionHistory> results;

  PersonHistoryResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PersonHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonHistoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PersonHistoryResponseToJson(this);

  // Add this factory method to handle direct array responses
  factory PersonHistoryResponse.fromJsonArray(List<dynamic> json) {
    final transactions = json
        .map((e) => TransactionHistory.fromJson(e as Map<String, dynamic>))
        .toList();

    return PersonHistoryResponse(
      count: transactions.length,
      next: null,
      previous: null,
      results: transactions,
    );
  }
}

@JsonSerializable()
class TransactionHistory {
  @JsonKey(name: 'transaction_id')
  final String transactionId;

  @JsonKey(name: 'transaction_type')
  final String transactionType;

  final double amount;

  final double fee;

  final String currency;

  final TransactionStatus status;

  final String? description;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'from_wallet_id')
  final String? fromWalletId;

  @JsonKey(name: 'to_wallet_id')
  final String? toWalletId;

  @JsonKey(name: 'contact_name')
  final String? contactName;

  @JsonKey(name: 'contact_phone')
  final String? contactPhone;

  @JsonKey(name: 'deliver_to_phone')
  final String? deliverToPhone;

  @JsonKey(name: 'gateway_transaction_id')
  final String? gatewayTransactionId;

  final Map<String, dynamic>? bank_beneficiary_info;

  final String? reference;

  @JsonKey(name: 'transaction_direction')
  final String transactionDirection;

  @JsonKey(name: 'other_party_info')
  final Map<String, dynamic>? otherPartyInfo;

  TransactionHistory({
    required this.transactionId,
    required this.transactionType,
    required this.amount,
    required this.fee,
    required this.currency,
    required this.status,
    this.description,
    required this.createdAt,
    this.fromWalletId,
    this.toWalletId,
    this.contactName,
    this.contactPhone,
    this.deliverToPhone,
    this.gatewayTransactionId,
    this.bank_beneficiary_info,
    this.reference,
    required this.transactionDirection,
    this.otherPartyInfo,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) {
    // Create a modified json map
    final modifiedJson = Map<String, dynamic>.from(json);

    // Handle double parsing safely for amount and fee if they are strings
    if (json['amount'] is String) {
      modifiedJson['amount'] = double.tryParse(json['amount']) ?? 0.0;
    }
    if (json['fee'] is String) {
      modifiedJson['fee'] = double.tryParse(json['fee']) ?? 0.0;
    }

    return _$TransactionHistoryFromJson(modifiedJson);
  }

  Map<String, dynamic> toJson() => _$TransactionHistoryToJson(this);

  // Parse created_at to DateTime
  DateTime get createdAtDateTime => DateTime.parse(createdAt);

  bool get isIncoming => transactionDirection == 'INCOMING';
  bool get isOutgoing => transactionDirection == 'OUTGOING';

  bool get isSuccessful => status == TransactionStatus.successful;
  bool get isPending => status == TransactionStatus.pending;
  bool get isFailed => status == TransactionStatus.failed;
}

// Enum for transaction status
enum TransactionStatus {
  @JsonValue('SUCCESSFUL')
  successful,

  @JsonValue('PENDING')
  pending,

  @JsonValue('FAILED')
  failed,

  @JsonValue('EXPIRED')
  expired,

  @JsonValue('UNKNOWN')
  unknown
}
