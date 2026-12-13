import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/di/app_providers.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _WidgetTestRepository implements NoticesRepository {
  _WidgetTestRepository({required this.notices, this.loadCompleter});

  final List<Notice> notices;
  Completer<NoticesPayload>? loadCompleter;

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
    if (loadCompleter != null && !loadCompleter!.isCompleted) {
      return loadCompleter!.future;
    }
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('Connection failed');
    }
    return NoticesPayload(
      serverTime: DateTime.parse('2026-12-09T21:00:00+06:00'),
      notices: notices,
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    if (failNextSave) {
      failNextSave = false;
      throw Exception('Save failed');
    }
  }

  @override
  Future<void> markAsUnread(String id) async {}

  @override
  Future<int> markAllAsRead() async => notices.length;
}

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return const {
      'app_title': 'Notices',
      'mark_all_read': 'Mark all read',
      'filter_all': 'All',
      'filter_unread': 'Unread',
      'filter_exams': 'Exams',
      'filter_classes': 'Classes',
      'category_exams': 'Exams',
      'category_classes': 'Classes',
      'category_general': 'General',
      'badge_new': 'New',
      'unread_count_label': '{count} unread',
      'empty_title': 'No notices yet',
      'empty_subtitle': 'New notices from your school show up here',
      'unread_empty_title': "You're all caught up",
      'unread_empty_subtitle': 'You have read every notice for now.',
      'error_title': "Couldn't load notices",
      'error_subtitle': 'Check your connection and try again.',
      'retry': 'Retry',
      'retry_upper': 'RETRY',
      'save_failed_single': "Couldn't mark as read",
      'swipe_mark_read': 'Mark read',
      'swipe_mark_unread': 'Mark unread',
      'time_hours_ago': '{count} h ago',
      'language_toggle_label': 'BN',
      'theme_toggle_tooltip': 'Toggle light/dark theme',
      'debug_tooltip': 'Debug failure controls',
    };
  }
}

Future<Widget> _buildTestApp(_WidgetTestRepository repo) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await EasyLocalization.ensureInitialized();

  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('bn')],
    path: 'assets/translations',
    assetLoader: const _TestAssetLoader(),
    fallbackLocale: const Locale('en'),
    startLocale: const Locale('en'),
    child: ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        noticesRepositoryProvider.overrideWithValue(repo),
      ],
      child: const Notice101App(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows skeleton while loading then renders notices', (
    tester,
  ) async {
    final completer = Completer<NoticesPayload>();
    final repo = _WidgetTestRepository(
      notices: const [],
      loadCompleter: completer,
    );

    await tester.pumpWidget(await _buildTestApp(repo));
    await tester.pump();
    expect(find.byType(NoticesSkeleton), findsOneWidget);

    completer.complete(
      NoticesPayload(
        serverTime: DateTime.parse('2026-12-09T21:00:00+06:00'),
        notices: [
          Notice(
            id: 'n_001',
            category: NoticeCategory.classes,
            titleEn: 'Class rescheduled',
            titleBn: 'ক্লাসের সময় পরিবর্তন',
            bodyEn: 'Tomorrow Math moves to 5 PM.',
            bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
            publishedAt: DateTime.parse('2026-12-09T19:00:00+06:00'),
            isRead: false,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('shows empty state when no notices exist', (tester) async {
    final repo = _WidgetTestRepository(notices: const []);
    await tester.pumpWidget(await _buildTestApp(repo));
    await tester.pumpAndSettle();

    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('shows error state and recovers on Retry', (tester) async {
    final repo = _WidgetTestRepository(
      notices: [
        Notice(
          id: 'n_001',
          category: NoticeCategory.classes,
          titleEn: 'Class rescheduled',
          titleBn: 'ক্লাসের সময় পরিবর্তন',
          bodyEn: 'Tomorrow Math moves to 5 PM.',
          bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
          publishedAt: DateTime.parse('2026-12-09T19:00:00+06:00'),
          isRead: false,
        ),
      ],
    )..setFailNextLoad(true);

    await tester.pumpWidget(await _buildTestApp(repo));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets(
    'tapping notice expands in place and failed save shows rollback snackbar',
    (tester) async {
      final repo = _WidgetTestRepository(
        notices: [
          Notice(
            id: 'n_001',
            category: NoticeCategory.classes,
            titleEn: 'Class rescheduled',
            titleBn: 'ক্লাসের সময় পরিবর্তন',
            bodyEn: 'Tomorrow Math moves to 5 PM.',
            bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
            publishedAt: DateTime.parse('2026-12-09T19:00:00+06:00'),
            isRead: false,
          ),
        ],
      )..setFailNextSave(true);

      await tester.pumpWidget(await _buildTestApp(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Class rescheduled'));
      await tester.pumpAndSettle();

      // Rolled back to unread and showing retry snackbar.
      expect(find.text("Couldn't mark as read"), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    },
  );
}
