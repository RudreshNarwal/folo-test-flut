import 'package:json_annotation/json_annotation.dart';

part 'topup_status_response.g.dart';

@JsonSerializable()
class TopupStatusResponse {
  TopupStatusResponse({
    required this.topupId,
    required this.externalUniqueId,
    required this.status,
    required this.amount,
    required this.currency,
    required this.description,
    required this.type,
    required this.gateway,
    required this.walletId,
    required this.created,
    required this.additionalFields,
  });

  factory TopupStatusResponse.fromJson(Map<String, dynamic> json) => _$TopupStatusResponseFromJson(json);

  final int topupId;
  
  final String externalUniqueId;
  
  final String status;
  
  final double amount;
  
  final String currency;
  
  final String description;
  
  final String type;
  
  final String gateway;
  
  final int walletId;
  
  final String created;
  
  final List<AdditionalField> additionalFields;

  Map<String, dynamic> toJson() => _$TopupStatusResponseToJson(this);
}

@JsonSerializable()
class AdditionalField {
  AdditionalField({
    required this.id,
    required this.value,
  });

  factory AdditionalField.fromJson(Map<String, dynamic> json) => _$AdditionalFieldFromJson(json);

  final String id;
  final String value;

  Map<String, dynamic> toJson() => _$AdditionalFieldToJson(this);
}