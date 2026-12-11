import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/dto/notice_dto.dart';
import 'package:notice_101/features/notices/data/local/read_state_store.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required Dio dio, required ReadStateStore store})
    : _dio = dio,
      _store = store;

  final Dio _dio;
  final ReadStateStore _store;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final localRead = _store.load();
      final items = (res.data!['notices'] as List).cast<Map<String, dynamic>>();
      final notices =
          items
              .map(
                (json) => NoticeDto.fromJson(
                  json,
                  // Server says read OR we remember it locally (restart case).
                  isRead:
                      json['is_read'] == true || localRead.contains(json['id']),
                ),
              )
              .where((n) => !unreadOnly || !n.isRead)
              .toList()
            ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return notices;
    } on DioException {
      throw const NoticeFailure(NoticeFailureType.network);
    } catch (_) {
      throw const NoticeFailure(NoticeFailureType.unknown);
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
      await _store.add(id);
    } on DioException {
      throw const NoticeFailure(NoticeFailureType.saveFailed);
    }
  }

  @override
  Future<int> markAllAsRead(List<String> unreadIds) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
      await _store.addAll(unreadIds);
      return res.data!['updated'] as int;
    } on DioException {
      throw const NoticeFailure(NoticeFailureType.saveFailed);
    }
  }
}
