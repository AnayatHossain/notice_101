import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// Category of a school notice.
enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'exams':
        return NoticeCategory.exams;
      case 'classes':
        return NoticeCategory.classes;
      default:
        return NoticeCategory.general;
    }
  }
}

/// Active filter chip on the Notices screen.
enum NoticeFilter { all, unread, exams, classes }

/// Domain entity representing a single bilingual notice.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  String localizedTitle(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;
}

/// Wrapper containing notices and deterministic server time for relative dates.
@freezed
abstract class NoticesPayload with _$NoticesPayload {
  const factory NoticesPayload({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesPayload;
}
