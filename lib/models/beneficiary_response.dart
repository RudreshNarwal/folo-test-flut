import 'package:json_annotation/json_annotation.dart';

part 'beneficiary_response.g.dart';

@JsonSerializable()
class BeneficiaryResponse {
  final int? id;
  @JsonKey(name: 'account_holder_name')
  final String accountHolderName;
  @JsonKey(name: 'account_number')
  final String accountNumber;
  @JsonKey(name: 'bank_code')
  final String bankCode;
  @JsonKey(name: 'branch_code')
  final String branchCode;
  @JsonKey(name: 'bank_name')
  final String bankName;
  @JsonKey(name: 'branch_name')
  final String branchName;
  final String nickname;
  @JsonKey(name: 'ia_active')
  final bool? isActive;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @JsonKey(name: 'last_used')
  final String? lastUsed;

  BeneficiaryResponse({
    this.id,
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankCode,
    required this.branchCode,
    required this.bankName,
    required this.branchName,
    required this.nickname,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.lastUsed,
  });

  factory BeneficiaryResponse.fromJson(Map<String, dynamic> json) =>
      _$BeneficiaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BeneficiaryResponseToJson(this);
} 