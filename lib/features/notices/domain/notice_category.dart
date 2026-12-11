enum NoticeCategory {
  exams,
  classes,
  general;

  /// Unknown values fall back to general, so bad data never crashes the app.
  static NoticeCategory fromKey(String key) {
    return NoticeCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => NoticeCategory.general,
    );
  }
}
