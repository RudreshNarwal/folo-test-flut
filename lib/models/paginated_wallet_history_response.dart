import 'package:json_annotation/json_annotation.dart';
import 'wallet_history_response.dart';

part 'paginated_wallet_history_response.g.dart';

@JsonSerializable()
class PaginatedWalletHistoryResponse {
  PaginatedWalletHistoryResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PaginatedWalletHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$PaginatedWalletHistoryResponseFromJson(json);

  final int count;
  final String? next;
  final String? previous;
  final List<WalletHistoryResponse> results;

  Map<String, dynamic> toJson() => _$PaginatedWalletHistoryResponseToJson(this);
} 