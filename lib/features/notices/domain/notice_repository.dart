import 'package:notice_101/features/notices/domain/notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  /// Marks the given ids as read. Returns how many were updated.
  Future<int> markAllAsRead(List<String> unreadIds);
}
