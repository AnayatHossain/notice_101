import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/app_providers.dart';
import '../../domain/entities/notice.dart';

part 'notices_providers.freezed.dart';
part 'notices_providers.g.dart';

/// Result of an optimistic mutation so the UI can show a rollback snackbar
/// with a Retry action when a save fails.
enum NoticeMutationOutcome { success, ignored, failed }

/// Immutable UI state for the Notices screen.
@freezed
abstract class NoticesViewState with _$NoticesViewState {
  const NoticesViewState._();

  const factory NoticesViewState({
    required List<Notice> notices,
    required DateTime serverTime,
    @Default(NoticeFilter.all) NoticeFilter filter,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> inFlightIds,
    @Default(false) bool isMarkingAllRead,
  }) = _NoticesViewState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<Notice> get filteredNotices {
    switch (filter) {
      case NoticeFilter.all:
        return notices;
      case NoticeFilter.unread:
        return notices.where((n) => !n.isRead).toList();
      case NoticeFilter.exams:
        return notices
            .where((n) => n.category == NoticeCategory.exams)
            .toList();
      case NoticeFilter.classes:
        return notices
            .where((n) => n.category == NoticeCategory.classes)
            .toList();
    }
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Manages notice loading, filtering, in-place expansion, and optimistic
/// mark-as-read with snapshot rollback and double-tap protection.
@Riverpod(retry: _noRetry)
class NoticesController extends _$NoticesController {
  @override
  Future<NoticesViewState> build() async {
    final repo = ref.watch(noticesRepositoryProvider);
    final payload = await repo.fetchNotices();
    return NoticesViewState(
      notices: payload.notices,
      serverTime: payload.serverTime,
    );
  }

  /// Pull-to-refresh or Retry from the error state.
  Future<void> refresh() async {
    final currentFilter = state.value?.filter ?? NoticeFilter.all;
    final currentExpanded = state.value?.expandedIds ?? <String>{};
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(noticesRepositoryProvider);
      final payload = await repo.fetchNotices();
      return NoticesViewState(
        notices: payload.notices,
        serverTime: payload.serverTime,
        filter: currentFilter,
        expandedIds: currentExpanded,
      );
    });
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null || current.filter == filter) return;
    state = AsyncData(current.copyWith(filter: filter));
  }

  /// Expands or collapses a notice in place. If the notice is unread,
  /// marks it read optimistically and rolls back on failure.
  Future<NoticeMutationOutcome> onNoticeTapped(String id) async {
    final current = state.value;
    if (current == null) return NoticeMutationOutcome.ignored;

    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null) return NoticeMutationOutcome.ignored;

    // Toggle in-place expansion smoothly.
    final nextExpanded = Set<String>.from(current.expandedIds);
    if (nextExpanded.contains(id)) {
      nextExpanded.remove(id);
    } else {
      nextExpanded.add(id);
    }

    if (notice.isRead) {
      state = AsyncData(current.copyWith(expandedIds: nextExpanded));
      return NoticeMutationOutcome.success;
    }

    // Double-tap guard: ignore duplicate mark-as-read while in flight.
    if (current.inFlightIds.contains(id) || current.isMarkingAllRead) {
      return NoticeMutationOutcome.ignored;
    }

    return _optimisticSetRead(
      id: id,
      targetRead: true,
      expandedOverride: nextExpanded,
    );
  }

  /// Retries marking a notice as read from the rollback snackbar.
  Future<NoticeMutationOutcome> retryMarkAsRead(String id) async {
    final current = state.value;
    if (current == null) return NoticeMutationOutcome.ignored;
    if (current.inFlightIds.contains(id) || current.isMarkingAllRead) {
      return NoticeMutationOutcome.ignored;
    }
    return _optimisticSetRead(id: id, targetRead: true);
  }

  /// Bonus: swipe to toggle read/unread with optimistic update and rollback.
  Future<NoticeMutationOutcome> toggleReadStatus(String id) async {
    final current = state.value;
    if (current == null) return NoticeMutationOutcome.ignored;
    if (current.inFlightIds.contains(id) || current.isMarkingAllRead) {
      return NoticeMutationOutcome.ignored;
    }
    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null) return NoticeMutationOutcome.ignored;

    return _optimisticSetRead(id: id, targetRead: !notice.isRead);
  }

  Future<NoticeMutationOutcome> _optimisticSetRead({
    required String id,
    required bool targetRead,
    Set<String>? expandedOverride,
  }) async {
    final current = state.value;
    if (current == null) return NoticeMutationOutcome.ignored;

    final previousNotices = current.notices;
    final updatedNotices = current.notices
        .map((n) => n.id == id ? n.copyWith(isRead: targetRead) : n)
        .toList();

    final nextInFlight = Set<String>.from(current.inFlightIds)..add(id);
    state = AsyncData(
      current.copyWith(
        notices: updatedNotices,
        expandedIds: expandedOverride ?? current.expandedIds,
        inFlightIds: nextInFlight,
      ),
    );

    try {
      final repo = ref.read(noticesRepositoryProvider);
      if (targetRead) {
        await repo.markAsRead(id);
      } else {
        await repo.markAsUnread(id);
      }
      final latest = state.value;
      if (latest != null) {
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(latest.copyWith(inFlightIds: cleared));
      }
      return NoticeMutationOutcome.success;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(
          latest.copyWith(notices: previousNotices, inFlightIds: cleared),
        );
      }
      return NoticeMutationOutcome.failed;
    }
  }

  /// Optimistically marks all notices as read, rolling back if the save fails.
  Future<NoticeMutationOutcome> markAllRead() async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAllRead ||
        current.unreadCount == 0) {
      return NoticeMutationOutcome.ignored;
    }

    final previousNotices = current.notices;
    final updatedNotices = current.notices
        .map((n) => n.copyWith(isRead: true))
        .toList();

    state = AsyncData(
      current.copyWith(notices: updatedNotices, isMarkingAllRead: true),
    );

    try {
      final repo = ref.read(noticesRepositoryProvider);
      await repo.markAllAsRead();
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(isMarkingAllRead: false));
      }
      return NoticeMutationOutcome.success;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(notices: previousNotices, isMarkingAllRead: false),
        );
      }
      return NoticeMutationOutcome.failed;
    }
  }
}
