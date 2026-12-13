// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Data transfer object for a single notice item from the mock API JSON.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.fromString(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: DateTime.parse(publishedAt),
    isRead: isRead,
    link: link,
  );
}

/// Top-level mock API response payload `{ server_time, notices }`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const NoticesResponseDto._();

  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);

  NoticesPayload toDomain() => NoticesPayload(
    serverTime: DateTime.parse(serverTime),
    notices: notices.map((dto) => dto.toDomain()).toList(),
  );
}
