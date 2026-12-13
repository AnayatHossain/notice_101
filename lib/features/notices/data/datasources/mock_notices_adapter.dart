import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_constants.dart';
import 'notices_local_datasource.dart';

/// Custom Dio [HttpClientAdapter] that serves the local mock JSON asset
/// and keeps notice read flags in memory across requests.
///
/// Endpoints:
/// - `GET /notices`
/// - `GET /notices?filter=unread`
/// - `POST /notices/{id}/read`
/// - `POST /notices/{id}/unread`
/// - `POST /notices/read-all`
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required NoticesLocalDatasource localDatasource,
    AssetBundle? assetBundle,
    Duration? loadDelay,
    Duration? saveDelay,
  }) : _localDatasource = localDatasource,
       _assetBundle = assetBundle ?? rootBundle,
       _loadDelay = loadDelay ?? AppConstants.kMockLoadDelay,
       _saveDelay = saveDelay ?? AppConstants.kMockSaveDelay;

  final NoticesLocalDatasource _localDatasource;
  final AssetBundle _assetBundle;
  final Duration _loadDelay;
  final Duration _saveDelay;

  String? _serverTime;
  List<Map<String, dynamic>>? _inMemoryNotices;

  /// One-shot debug switches to demonstrate Error state and Rollback snackbar.
  bool failNextLoad = false;
  bool failNextSave = false;

  Future<void> _ensureSeeded() async {
    if (_inMemoryNotices != null && _serverTime != null) return;

    final raw = await _assetBundle.loadString(
      AppConstants.mockNoticesAssetPath,
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _serverTime =
        decoded['server_time'] as String? ?? DateTime.now().toIso8601String();

    final rawList = (decoded['notices'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    final persistedRead = _localDatasource.getReadIds();
    final persistedUnread = _localDatasource.getUnreadOverrideIds();

    _inMemoryNotices = rawList.map((item) {
      final copy = Map<String, dynamic>.from(item);
      final id = copy['id'] as String;
      if (persistedRead.contains(id)) {
        copy['is_read'] = true;
      } else if (persistedUnread.contains(id)) {
        copy['is_read'] = false;
      }
      return copy;
    }).toList();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(_loadDelay);
      if (failNextLoad) {
        failNextLoad = false;
        return _jsonResponse({
          'message': 'Simulated network failure',
        }, statusCode: 503);
      }

      await _ensureSeeded();
      final filter = options.queryParameters['filter'];
      final notices = _inMemoryNotices!;
      final filtered = filter == 'unread'
          ? notices.where((n) => n['is_read'] == false).toList()
          : notices;

      return _jsonResponse({'server_time': _serverTime, 'notices': filtered});
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await Future<void>.delayed(_saveDelay);
      if (failNextSave) {
        failNextSave = false;
        return _jsonResponse({
          'message': 'Simulated save failure',
        }, statusCode: 500);
      }

      await _ensureSeeded();
      var updatedCount = 0;
      final allIds = <String>[];
      for (final item in _inMemoryNotices!) {
        allIds.add(item['id'] as String);
        if (item['is_read'] == false) {
          item['is_read'] = true;
          updatedCount++;
        }
      }
      return _jsonResponse({'updated': updatedCount, 'ids': allIds});
    }

    if (method == 'POST' && path.startsWith('/notices/')) {
      final segments = path.split('/').where((s) => s.isNotEmpty).toList();
      if (segments.length == 3 &&
          segments[0] == 'notices' &&
          (segments[2] == 'read' || segments[2] == 'unread')) {
        await Future<void>.delayed(_saveDelay);
        if (failNextSave) {
          failNextSave = false;
          return _jsonResponse({
            'message': 'Simulated save failure',
          }, statusCode: 500);
        }

        await _ensureSeeded();
        final id = segments[1];
        final targetRead = segments[2] == 'read';
        final match = _inMemoryNotices!.where((n) => n['id'] == id).firstOrNull;
        if (match == null) {
          return _jsonResponse({
            'message': 'Notice not found',
          }, statusCode: 404);
        }
        match['is_read'] = targetRead;
        return _jsonResponse({'id': id, 'is_read': targetRead});
      }
    }

    return _jsonResponse({'message': 'Route not found'}, statusCode: 404);
  }

  ResponseBody _jsonResponse(
    Map<String, dynamic> body, {
    int statusCode = 200,
  }) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
