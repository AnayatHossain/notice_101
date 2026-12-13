import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/const/app_constants.dart';

/// Persists notice read-state overrides locally via [SharedPreferences]
/// so read/unread status survives app restarts.
class NoticesLocalDatasource {
  NoticesLocalDatasource(this._prefs);

  final SharedPreferences _prefs;

  Set<String> getReadIds() {
    return (_prefs.getStringList(AppConstants.prefReadIdsKey) ?? const [])
        .toSet();
  }

  Set<String> getUnreadOverrideIds() {
    return (_prefs.getStringList(AppConstants.prefUnreadOverrideIdsKey) ??
            const [])
        .toSet();
  }

  Future<void> saveRead(String id) async {
    final readIds = getReadIds()..add(id);
    final unreadOverrides = getUnreadOverrideIds()..remove(id);
    await _prefs.setStringList(AppConstants.prefReadIdsKey, readIds.toList());
    await _prefs.setStringList(
      AppConstants.prefUnreadOverrideIdsKey,
      unreadOverrides.toList(),
    );
  }

  Future<void> saveUnread(String id) async {
    final readIds = getReadIds()..remove(id);
    final unreadOverrides = getUnreadOverrideIds()..add(id);
    await _prefs.setStringList(AppConstants.prefReadIdsKey, readIds.toList());
    await _prefs.setStringList(
      AppConstants.prefUnreadOverrideIdsKey,
      unreadOverrides.toList(),
    );
  }

  Future<void> saveAllRead(Iterable<String> ids) async {
    final readIds = getReadIds()..addAll(ids);
    await _prefs.setStringList(AppConstants.prefReadIdsKey, readIds.toList());
    await _prefs.setStringList(AppConstants.prefUnreadOverrideIdsKey, const []);
  }
}
