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
    final transactions = json.map((e) => 
      TransactionHistory.fromJson(e as Map<String, dynamic>)
    ).toList();
    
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
  final String id;
  
  @JsonKey(name: 'transaction_id')
  final String transactionId;
  
  @JsonKey(name: 'transaction_type')
  final String transactionType;
  
  final double amount;
  
  final String currency;
  
  final TransactionStatus status;
  
  @JsonKey(name: 'from_wallet_id')
  final String fromWalletId;
  
  @JsonKey(name: 'to_wallet_id')
  final String toWalletId;
  
  @JsonKey(name: 'contact_name')
  final String? contactName;
  
  @JsonKey(name: 'contact_phone')
  final String? contactPhone;
  
  final String? description;
  
  @JsonKey(name: 'created_at')
  final String createdAt;
  
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  TransactionHistory({
    required this.id,
    required this.transactionId,
    required this.transactionType,
    required this.amount,
    required this.currency,
    required this.status,
    required this.fromWalletId,
    required this.toWalletId,
    this.contactName,
    this.contactPhone,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) {
    // Convert status string to enum
    String statusStr = json['status'] as String;
    TransactionStatus status;
    
    switch (statusStr) {
      case 'COMPLETED':
        status = TransactionStatus.completed;
        break;
      case 'PENDING':
        status = TransactionStatus.pending;
        break;
      case 'FAILED':
        status = TransactionStatus.failed;
        break;
      default:
        status = TransactionStatus.unknown;
    }
    
    // Create a modified json with the status as enum
    final modifiedJson = Map<String, dynamic>.from(json);
    modifiedJson['status'] = status;
    
    return _$TransactionHistoryFromJson(modifiedJson);
  }

  Map<String, dynamic> toJson() => _$TransactionHistoryToJson(this);
  
  // Parse created_at to DateTime
  DateTime get createdAtDateTime => DateTime.parse(createdAt);

  // Helper method to determine if this transaction is incoming
  bool isIncoming(String myWalletId) => toWalletId == myWalletId;
  
  // Helper getter for UI display
  bool get isSuccessful => status == TransactionStatus.completed;
  bool get isPending => status == TransactionStatus.pending;
  bool get isFailed => status == TransactionStatus.failed;
}

// Enum for transaction status
enum TransactionStatus {
  @JsonValue('COMPLETED') 
  completed,
  
  @JsonValue('PENDING') 
  pending,
  
  @JsonValue('FAILED') 
  failed,
  
  @JsonValue('UNKNOWN') 
  unknown
} 