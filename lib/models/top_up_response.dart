import 'package:json_annotation/json_annotation.dart';
import 'transaction_response.dart';

part 'top_up_response.g.dart';

@JsonSerializable()
class TopUpResponse {
  TopUpResponse({
    required this.message,
    required this.transaction,
  });

  factory TopUpResponse.fromJson(Map<String, dynamic> json) => _$TopUpResponseFromJson(json);

  final String message;
  
  final TransactionResponse transaction;

  Map<String, dynamic> toJson() => _$TopUpResponseToJson(this);
}