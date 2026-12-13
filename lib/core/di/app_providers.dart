import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notices/data/datasources/mock_notices_adapter.dart';
import '../../features/notices/data/datasources/notices_local_datasource.dart';
import '../../features/notices/data/repositories/notices_repository_impl.dart';
import '../../features/notices/domain/repositories/notices_repository.dart';
import '../const/app_constants.dart';

part 'app_providers.g.dart';

/// Overridden in `main.dart` with the initialized [SharedPreferences] instance.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
}

@Riverpod(keepAlive: true)
NoticesLocalDatasource noticesLocalDatasource(Ref ref) {
  return NoticesLocalDatasource(ref.watch(sharedPreferencesProvider));
}

@Riverpod(keepAlive: true)
MockNoticesAdapter mockNoticesAdapter(Ref ref) {
  return MockNoticesAdapter(
    localDatasource: ref.watch(noticesLocalDatasourceProvider),
  );
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final client = Dio(
    BaseOptions(
      baseUrl: 'https://mock.notice101.local',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  client.httpClientAdapter = ref.watch(mockNoticesAdapterProvider);
  return client;
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  return NoticesRepositoryImpl(
    dio: ref.watch(dioProvider),
    mockAdapter: ref.watch(mockNoticesAdapterProvider),
    localDatasource: ref.watch(noticesLocalDatasourceProvider),
  );
}

/// Persisted Light/Dark/System theme mode controller.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(AppConstants.prefThemeModeKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> toggle(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      AppConstants.prefThemeModeKey,
      next == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
