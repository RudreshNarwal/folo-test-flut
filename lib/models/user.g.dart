// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      pkid: json['pkid'] as int,
      id: json['id'] as String,
      lastLogin: json['last_login'] == null
          ? null
          : DateTime.parse(json['last_login'] as String),
      firstName: json['first_name'] as String,
      middleName: json['middle_name'] as String? ?? '',
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      dob: DateTime.parse(json['dob'] as String),
      nationId: json['nation_id'] as String,
      countryCode: json['country_code'] as String,
      isMobileVerified: json['is_mobile_verified'] as bool,
      isEmailVerified: json['is_email_verified'] as bool,
      mobile: json['mobile'] as String,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'pkid': instance.pkid,
      'id': instance.id,
      'last_login': instance.lastLogin?.toIso8601String(),
      'first_name': instance.firstName,
      'middle_name': instance.middleName,
      'last_name': instance.lastName,
      'email': instance.email,
      'dob': instance.dob.toIso8601String(),
      'mobile': instance.mobile,
      'is_mobile_verified': instance.isMobileVerified,
      'is_email_verified': instance.isEmailVerified,
      'nation_id': instance.nationId,
      'country_code': instance.countryCode,
    };
