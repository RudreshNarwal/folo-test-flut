import 'package:json_annotation/json_annotation.dart';

part 'document_response.g.dart';

@JsonSerializable()
class DocumentResponse {
  DocumentResponse({
    required this.id,
    this.documentType = '',
    this.mediaType = '',
    this.signedS3Url='',
    this.documentNumber,
  });

  factory DocumentResponse.fromJson(Map<String, dynamic> json) =>
      _$DocumentResponseFromJson(json);

  final int id;
  @JsonKey(name: 'document_type')
  final String documentType;
  @JsonKey(name: 'media_type')
  final String mediaType;
  @JsonKey(name: 'signed_s3_url')
  final String signedS3Url;
  @JsonKey(name: 'document_number')
  final String? documentNumber;

  Map<String, dynamic> toJson() => _$DocumentResponseToJson(this);
}