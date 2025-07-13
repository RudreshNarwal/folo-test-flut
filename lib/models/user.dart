import 'package:folomoney/models/document_response.dart';
import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';
import 'address_response.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  User({
    required this.pkid,
    required this.id,
    this.lastLogin,
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    this.email = '',
    this.dob,
    this.nationId = '',
    this.countryCode = '',
    required this.isMobileVerified,
    required this.isEmailVerified,
    required this.mobile,
    this.gender,
    this.maritalStatus,
    this.country,
    this.city,
    this.title,
    this.documents = const [],
    this.address,
    this.districtOfBirth,
    this.employmentStatus,
    this.expectedMonthlyPayments,
    this.actingAsIntermediary,
    this.occupationId,
    this.accountPurpose,
    this.accountPurposeOther,
    this.sourceOfFunds,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  final int pkid;
  final String id;
  @JsonKey(name: Keys.lastLogin)
  final DateTime? lastLogin;
  @JsonKey(name: Keys.firstName)
  final String firstName;
  @JsonKey(name: Keys.middleName)
  final String middleName;
  @JsonKey(name: Keys.lastName)
  final String lastName;
  final String email;
  final DateTime? dob;
  final String mobile;
  @JsonKey(name: Keys.isMobileVerified)
  final bool isMobileVerified;
  @JsonKey(name: Keys.isEmailVerified)
  final bool isEmailVerified;
  @JsonKey(name: Keys.nationId)
  final String nationId;
  @JsonKey(name: Keys.countryCode)
  final String countryCode;
  final String? gender;
  @JsonKey(name: Keys.maritalStatus)
  final String? maritalStatus;
  final String? country;
  final String? city;
  @JsonKey(name: Keys.districtOfBirth)
  final String? districtOfBirth;
  final String? title;
  final List<DocumentResponse?> documents;
  final AddressResponse? address;
  @JsonKey(name: 'employment_status')
  final String? employmentStatus;
  @JsonKey(name: 'expected_monthly_payments')
  final String? expectedMonthlyPayments;
  @JsonKey(name: 'acting_as_intermediary')
  final bool? actingAsIntermediary;
  @JsonKey(name: 'occupation_id')
  final int? occupationId;
  @JsonKey(name: 'account_purpose')
  final String? accountPurpose;
  @JsonKey(name: 'account_purpose_other')
  final String? accountPurposeOther;
  @JsonKey(name: 'source_of_funds')
  final String? sourceOfFunds;

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
