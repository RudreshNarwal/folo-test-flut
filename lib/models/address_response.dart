import 'package:json_annotation/json_annotation.dart';

part 'address_response.g.dart';

@JsonSerializable()
class AddressResponse {
  AddressResponse({
    required this.addressType,
    required this.city,
    required this.country,
    required this.line1,
    this.line2='',
    required this.state,
    required this.code,
    this.countryMaster,
    this.stateMaster,
  });

  factory AddressResponse.fromJson(Map<String, dynamic> json) =>
      _$AddressResponseFromJson(json);

  @JsonKey(name: 'address_type')
  final String addressType;
  final String city;
  final String country;
  final String line1;
  final String line2;
  final String state;
  final String? code;
  @JsonKey(name: 'country_master')
  final int? countryMaster;
  @JsonKey(name: 'state_master')
  final int? stateMaster;

  Map<String, dynamic> toJson() => _$AddressResponseToJson(this);

  @override
  String toString() {
    return 'AddressResponse(addressType: $addressType, city: $city, country: $country, line1: $line1, line2: $line2, state: $state, code: $code)';
  }
}