// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_wallet_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginatedWalletHistoryResponse _$PaginatedWalletHistoryResponseFromJson(
        Map<String, dynamic> json) =>
    PaginatedWalletHistoryResponse(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map((e) => WalletHistoryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PaginatedWalletHistoryResponseToJson(
        PaginatedWalletHistoryResponse instance) =>
    <String, dynamic>{
      'count': instance.count,
      'next': instance.next,
      'previous': instance.previous,
      'results': instance.results,
    };
