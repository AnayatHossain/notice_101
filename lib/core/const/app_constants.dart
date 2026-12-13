/// Application-wide constants for mock networking and local persistence.
class AppConstants {
  const AppConstants._();

  /// Required 5-second delay on mock notice loads so skeletons are verifiable.
  static const Duration kMockLoadDelay = Duration(seconds: 5);

  /// Shorter delay for optimistic mark-read / mark-all-read mutations.
  static const Duration kMockSaveDelay = Duration(milliseconds: 500);

  /// Local asset path for the 12 bilingual mock notices.
  static const String mockNoticesAssetPath = 'assets/mock/notices.json';

  /// SharedPreferences keys for persisting read-state overrides across restarts.
  static const String prefReadIdsKey = 'notice_101_read_ids';
  static const String prefUnreadOverrideIdsKey =
      'notice_101_unread_override_ids';
  static const String prefThemeModeKey = 'notice_101_theme_mode';
}
