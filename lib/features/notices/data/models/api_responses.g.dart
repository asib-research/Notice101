// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_responses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticesResponseDto _$NoticesResponseDtoFromJson(Map<String, dynamic> json) =>
    _NoticesResponseDto(
      serverTime: json['server_time'] as String,
      notices: (json['notices'] as List<dynamic>)
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NoticesResponseDtoToJson(_NoticesResponseDto instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime,
      'notices': instance.notices,
    };

_NoticeReadResponseDto _$NoticeReadResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticeReadResponseDto(
  id: json['id'] as String,
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$NoticeReadResponseDtoToJson(
  _NoticeReadResponseDto instance,
) => <String, dynamic>{'id': instance.id, 'is_read': instance.isRead};

_NoticesReadAllResponseDto _$NoticesReadAllResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticesReadAllResponseDto(updated: (json['updated'] as num).toInt());

Map<String, dynamic> _$NoticesReadAllResponseDtoToJson(
  _NoticesReadAllResponseDto instance,
) => <String, dynamic>{'updated': instance.updated};
