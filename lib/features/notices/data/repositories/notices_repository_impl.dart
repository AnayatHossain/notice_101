import 'package:dio/dio.dart';

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';
import '../models/notice_dto.dart';
import '../datasources/mock_notices_adapter.dart';
import '../datasources/notices_local_datasource.dart';

/// Repository implementation backed by Dio + [MockNoticesAdapter]
/// and [NoticesLocalDatasource] for read-state persistence across restarts.
class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required Dio dio,
    required MockNoticesAdapter mockAdapter,
    required NoticesLocalDatasource localDatasource,
  }) : _dio = dio,
       _mockAdapter = mockAdapter,
       _localDatasource = localDatasource;

  final Dio _dio;
  final MockNoticesAdapter _mockAdapter;
  final NoticesLocalDatasource _localDatasource;

  @override
  bool get failNextLoad => _mockAdapter.failNextLoad;

  @override
  bool get failNextSave => _mockAdapter.failNextSave;

  @override
  void setFailNextLoad(bool value) {
    _mockAdapter.failNextLoad = value;
  }

  @override
  void setFailNextSave(bool value) {
    _mockAdapter.failNextSave = value;
  }

  @override
  Future<NoticesPayload> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final data = response.data;
    if (data == null) {
      return NoticesPayload(serverTime: DateTime.now(), notices: const []);
    }
    return NoticesResponseDto.fromJson(data).toDomain();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    await _localDatasource.saveRead(id);
  }

  @override
  Future<void> markAsUnread(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
    await _localDatasource.saveUnread(id);
  }

  @override
  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    final ids =
        (response.data?['ids'] as List<dynamic>?)?.cast<String>() ?? const [];
    await _localDatasource.saveAllRead(ids);
    return (response.data?['updated'] as num?)?.toInt() ?? 0;
  }
}
