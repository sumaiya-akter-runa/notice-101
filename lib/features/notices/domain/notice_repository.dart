import 'package:notice_101/features/notices/domain/notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  /// Returns how many notices were updated.
  Future<int> markAllAsRead();
}
