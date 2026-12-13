import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

part 'notices_state.freezed.dart';

enum NoticeFilter { all, unread }

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter filter,
    NoticeCategory? category,
    @Default(<String>{}) Set<String> pendingIds,
    @Default(<String>{}) Set<String> expandedIds,
  }) = _NoticesState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<Notice> get visible => notices.where((n) {
    // NEW: a notice opened in the Unread filter stays visible until the
    // student collapses it, so the full text can actually be read.
    final keepOpen = n.isRead && expandedIds.contains(n.id);
    if (filter == NoticeFilter.unread && n.isRead && !keepOpen) return false;
    if (category != null && n.category != category) return false;
    return true;
  }).toList();
}
