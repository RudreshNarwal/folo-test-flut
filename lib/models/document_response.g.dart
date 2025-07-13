// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DocumentResponse _$DocumentResponseFromJson(Map<String, dynamic> json) =>
    DocumentResponse(
      id: (json['id'] as num).toInt(),
      documentType: json['document_type'] as String? ?? '',
      mediaType: json['media_type'] as String? ?? '',
      signedS3Url: json['signed_s3_url'] as String? ?? '',
      documentNumber: json['document_number'] as String?,
    );

Map<String, dynamic> _$DocumentResponseToJson(DocumentResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'document_type': instance.documentType,
      'media_type': instance.mediaType,
      'signed_s3_url': instance.signedS3Url,
      'document_number': instance.documentNumber,
    };
