import 'package:folomoney/utilities/helper.dart';
import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'transaction_response_old.g.dart';

@JsonSerializable()
class TransactionResponseOld {
  TransactionResponseOld(
      {required this.pkid,
      required this.createdOn,
      required this.type,
      this.isActive = false,
      required this.status,
      required this.amount,
      required this.updatedOn});

  factory TransactionResponseOld.fromJson(Map<String, dynamic> json) => _$TransactionResponseOldFromJson(json);

  final int pkid;
  @JsonKey(name: Keys.createdOn)
  final DateTime createdOn;
  @JsonKey(name: Keys.updatedOn)
  final DateTime updatedOn;
  @JsonKey(name: Keys.isActive)
  final bool isActive;
  final String type;
  final String status;
  @JsonKey(fromJson: Helper.toInt)
  final int amount;

  Map<String, dynamic> toJson() => _$TransactionResponseOldToJson(this);
}
