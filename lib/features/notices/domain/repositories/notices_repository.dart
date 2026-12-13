import '../entities/notice.dart';

/// Domain contract for fetching and updating student notices.
///
/// Presentation depends only on this interface—never on the data layer.
abstract interface class NoticesRepository {
  Future<NoticesPayload> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();

  bool get failNextLoad;
  bool get failNextSave;

  void setFailNextLoad(bool value);
  void setFailNextSave(bool value);
}
