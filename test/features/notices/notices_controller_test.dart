import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/di/app_providers.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository({required this.initialNotices});

  final List<Notice> initialNotices;
  final DateTime serverTime = DateTime.parse('2026-12-09T21:00:00+06:00');

  int markReadCalls = 0;
  int markAllReadCalls = 0;
  Completer<void>? pendingMarkRead;

  @override
  bool failNextLoad = false;

  @override
  bool failNextSave = false;

  @override
  void setFailNextLoad(bool value) => failNextLoad = value;

  @override
  void setFailNextSave(bool value) => failNextSave = value;

  @override
  Future<NoticesPayload> fetchNotices({bool unreadOnly = false}) async {
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('Network error');
    }
    final list = unreadOnly
        ? initialNotices.where((n) => !n.isRead).toList()
        : initialNotices;
    return NoticesPayload(serverTime: serverTime, notices: list);
  }

  @override
  Future<void> markAsRead(String id) async {
    markReadCalls++;
    if (pendingMarkRead != null) {
      await pendingMarkRead!.future;
    }
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Save failed');
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Save failed');
    }
  }

  @override
  Future<int> markAllAsRead() async {
    markAllReadCalls++;
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Save all failed');
    }
    return initialNotices.where((n) => !n.isRead).length;
  }
}

List<Notice> _sampleNotices() => [
  Notice(
    id: 'n_001',
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Math class moves to 5 PM.',
    bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
    publishedAt: DateTime.parse('2026-12-09T19:00:00+06:00'),
    isRead: false,
  ),
  Notice(
    id: 'n_002',
    category: NoticeCategory.exams,
    titleEn: 'Exam reminder',
    titleBn: 'পরীক্ষার অনুস্মারক',
    bodyEn: 'Model Test 2 starts tomorrow.',
    bodyBn: 'মডেল টেস্ট ২ আগামীকাল।',
    publishedAt: DateTime.parse('2026-12-09T16:00:00+06:00'),
    isRead: false,
  ),
  Notice(
    id: 'n_003',
    category: NoticeCategory.general,
    titleEn: 'Holiday notice',
    titleBn: 'ছুটির বিজ্ঞপ্তি',
    bodyEn: 'Closed on Monday.',
    bodyBn: 'সোমবার বন্ধ থাকবে।',
    publishedAt: DateTime.parse('2026-12-07T12:00:00+06:00'),
    isRead: true,
  ),
];

ProviderContainer _makeContainer(FakeNoticesRepository repo) {
  return ProviderContainer(
    overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
  );
}

void main() {
  test('initial load populates notices and unread count', () async {
    final repo = FakeNoticesRepository(initialNotices: _sampleNotices());
    final container = _makeContainer(repo);
    addTearDown(container.dispose);

    final state = await container.read(noticesControllerProvider.future);
    expect(state.notices, hasLength(3));
    expect(state.unreadCount, 2);
  });

  test('filter logic filters All, Unread, Exams, and Classes', () async {
    final repo = FakeNoticesRepository(initialNotices: _sampleNotices());
    final container = _makeContainer(repo);
    addTearDown(container.dispose);

    await container.read(noticesControllerProvider.future);
    final notifier = container.read(noticesControllerProvider.notifier);

    expect(
      container.read(noticesControllerProvider).value!.filteredNotices,
      hasLength(3),
    );

    notifier.setFilter(NoticeFilter.unread);
    expect(
      container.read(noticesControllerProvider).value!.filteredNotices,
      hasLength(2),
    );

    notifier.setFilter(NoticeFilter.exams);
    final exams = container
        .read(noticesControllerProvider)
        .value!
        .filteredNotices;
    expect(exams, hasLength(1));
    expect(exams.first.id, 'n_002');

    notifier.setFilter(NoticeFilter.classes);
    final classes = container
        .read(noticesControllerProvider)
        .value!
        .filteredNotices;
    expect(classes, hasLength(1));
    expect(classes.first.id, 'n_001');
  });

  test(
    'tapping unread notice marks read optimistically and rolls back on failure',
    () async {
      final repo = FakeNoticesRepository(initialNotices: _sampleNotices());
      repo.setFailNextSave(true);
      final container = _makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(noticesControllerProvider.future);
      final notifier = container.read(noticesControllerProvider.notifier);

      final outcome = await notifier.onNoticeTapped('n_001');
      expect(outcome, NoticeMutationOutcome.failed);

      final state = container.read(noticesControllerProvider).value!;
      final n1 = state.notices.firstWhere((n) => n.id == 'n_001');
      expect(n1.isRead, isFalse);
      expect(state.unreadCount, 2);
    },
  );

  test(
    'double-tap guard ignores second mark while save is in flight',
    () async {
      final repo = FakeNoticesRepository(initialNotices: _sampleNotices());
      repo.pendingMarkRead = Completer<void>();
      final container = _makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(noticesControllerProvider.future);
      final notifier = container.read(noticesControllerProvider.notifier);

      final firstFuture = notifier.onNoticeTapped('n_001');
      final secondOutcome = await notifier.retryMarkAsRead('n_001');
      expect(secondOutcome, NoticeMutationOutcome.ignored);
      expect(repo.markReadCalls, 1);

      repo.pendingMarkRead!.complete();
      final firstOutcome = await firstFuture;
      expect(firstOutcome, NoticeMutationOutcome.success);
    },
  );

  test('markAllRead marks all read and rolls back on failure', () async {
    final repo = FakeNoticesRepository(initialNotices: _sampleNotices());
    repo.setFailNextSave(true);
    final container = _makeContainer(repo);
    addTearDown(container.dispose);

    await container.read(noticesControllerProvider.future);
    final notifier = container.read(noticesControllerProvider.notifier);

    final failOutcome = await notifier.markAllRead();
    expect(failOutcome, NoticeMutationOutcome.failed);
    expect(container.read(noticesControllerProvider).value!.unreadCount, 2);

    final successOutcome = await notifier.markAllRead();
    expect(successOutcome, NoticeMutationOutcome.success);
    expect(container.read(noticesControllerProvider).value!.unreadCount, 0);
  });
}
