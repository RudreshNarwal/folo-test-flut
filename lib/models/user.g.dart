// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      pkid: (json['pkid'] as num).toInt(),
      id: json['id'] as String,
      lastLogin: json['last_login'] == null
          ? null
          : DateTime.parse(json['last_login'] as String),
      firstName: json['first_name'] as String,
      middleName: json['middle_name'] as String? ?? '',
      lastName: json['last_name'] as String,
      email: json['email'] as String? ?? '',
      dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
      nationId: json['nation_id'] as String? ?? '',
      countryCode: json['country_code'] as String? ?? '',
      isMobileVerified: json['is_mobile_verified'] as bool,
      isEmailVerified: json['is_email_verified'] as bool,
      mobile: json['mobile'] as String,
      gender: json['gender'] as String?,
      maritalStatus: json['marital_status'] as String?,
      country: json['country'] as String?,
      city: json['city'] as String?,
      title: json['title'] as String?,
      documents: (json['documents'] as List<dynamic>?)
              ?.map((e) => e == null
                  ? null
                  : DocumentResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      address: json['address'] == null
          ? null
          : AddressResponse.fromJson(json['address'] as Map<String, dynamic>),
      districtOfBirth: json['district_of_birth'] as String?,
      employmentStatus: json['employment_status'] as String?,
      expectedMonthlyPayments: json['expected_monthly_payments'] as String?,
      actingAsIntermediary: json['acting_as_intermediary'] as bool?,
      occupationId: (json['occupation_id'] as num?)?.toInt(),
      accountPurpose: json['account_purpose'] as String?,
      accountPurposeOther: json['account_purpose_other'] as String?,
      sourceOfFunds: json['source_of_funds'] as String?,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'pkid': instance.pkid,
      'id': instance.id,
      'last_login': instance.lastLogin?.toIso8601String(),
      'first_name': instance.firstName,
      'middle_name': instance.middleName,
      'last_name': instance.lastName,
      'email': instance.email,
      'dob': instance.dob?.toIso8601String(),
      'mobile': instance.mobile,
      'is_mobile_verified': instance.isMobileVerified,
      'is_email_verified': instance.isEmailVerified,
      'nation_id': instance.nationId,
      'country_code': instance.countryCode,
      'gender': instance.gender,
      'marital_status': instance.maritalStatus,
      'country': instance.country,
      'city': instance.city,
      'district_of_birth': instance.districtOfBirth,
      'title': instance.title,
      'documents': instance.documents,
      'address': instance.address,
      'employment_status': instance.employmentStatus,
      'expected_monthly_payments': instance.expectedMonthlyPayments,
      'acting_as_intermediary': instance.actingAsIntermediary,
      'occupation_id': instance.occupationId,
      'account_purpose': instance.accountPurpose,
      'account_purpose_other': instance.accountPurposeOther,
      'source_of_funds': instance.sourceOfFunds,
    };
