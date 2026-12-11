enum NoticeFailureType { network, saveFailed, unknown }

class NoticeFailure implements Exception {
  const NoticeFailure(this.type);

  final NoticeFailureType type;
}
