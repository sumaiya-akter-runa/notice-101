import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_repository_provider.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

@Riverpod(keepAlive: true, retry: _noRetry)
class NoticesController extends _$NoticesController {
  bool _markingAll = false;

  @override
  Future<NoticesState> build() async {
    final repo = ref.watch(noticeRepositoryProvider);
    final notices = await repo.fetchNotices();
    return NoticesState(notices: notices);
  }

  /// Pull to refresh and the Retry button both call this.
  Future<void> reload() async {
    final previous = state.value;
    final repo = ref.read(noticeRepositoryProvider);
    try {
      final notices = await repo.fetchNotices();
      state = AsyncData(
        (previous ?? const NoticesState(notices: [])).copyWith(
          notices: notices,
          pendingIds: const {},
        ),
      );
    } catch (error, stack) {
      // Keep showing old data on refresh failure; show error only if none.
      if (previous == null) state = AsyncError(error, stack);
      rethrow;
    }
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(filter: filter));
  }

  /// Tapping the selected category again clears it.
  void setCategory(NoticeCategory category) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        category: current.category == category ? null : category,
      ),
    );
  }

  void toggleExpanded(String id) {
    final current = state.value;
    if (current == null) return;
    final next = {...current.expandedIds};
    if (!next.remove(id)) next.add(id);
    state = AsyncData(current.copyWith(expandedIds: next));
  }

  /// Optimistic: flip to read now, save in the background, roll back on failure.
  /// Returns false if the save failed, so the screen can show the snackbar.
  Future<bool> markAsRead(String id) async {
    final current = state.value;
    if (current == null) return true;

    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return true;
    if (current.pendingIds.contains(id)) return true; // double-tap guard

    state = AsyncData(
      current.copyWith(
        notices: _setRead(current.notices, {id}, true),
        pendingIds: {...current.pendingIds, id},
      ),
    );

    try {
      await ref.read(noticeRepositoryProvider).markAsRead(id);
      _finish({id});
      return true;
    } catch (_) {
      final now = state.value;
      if (now != null) {
        state = AsyncData(
          now.copyWith(
            notices: _setRead(now.notices, {id}, false),
            pendingIds: {...now.pendingIds}..remove(id),
          ),
        );
      }
      return false;
    }
  }

  /// Optimistic: everything flips to read now; the list is restored on failure.
  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null || _markingAll) return true; // double-tap guard

    final unreadIds = [
      for (final n in current.notices)
        if (!n.isRead) n.id,
    ];
    if (unreadIds.isEmpty) return true;

    _markingAll = true;
    final snapshot = current.notices; // saved for rollback
    state = AsyncData(
      current.copyWith(
        notices: _setRead(current.notices, unreadIds.toSet(), true),
        pendingIds: {...current.pendingIds, ...unreadIds},
      ),
    );

    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead(unreadIds);
      _finish(unreadIds.toSet());
      return true;
    } catch (_) {
      final now = state.value;
      if (now != null) {
        state = AsyncData(
          now.copyWith(
            notices: snapshot,
            pendingIds: {...now.pendingIds}..removeAll(unreadIds),
          ),
        );
      }
      return false;
    } finally {
      _markingAll = false;
    }
  }

  void _finish(Set<String> ids) {
    final now = state.value;
    if (now == null) return;
    state = AsyncData(
      now.copyWith(pendingIds: {...now.pendingIds}..removeAll(ids)),
    );
  }

  List<Notice> _setRead(List<Notice> list, Set<String> ids, bool value) {
    return [
      for (final n in list) ids.contains(n.id) ? n.copyWith(isRead: value) : n,
    ];
  }
}

Duration? _noRetry(int retryCount, Object error) => null;
