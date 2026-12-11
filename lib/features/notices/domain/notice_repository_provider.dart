import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository_provider.g.dart';

/// Overridden at app start (see main.dart). Keeps UI free of the data layer.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('noticeRepository must be overridden');
}
