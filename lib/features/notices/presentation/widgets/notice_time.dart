import 'package:easy_localization/easy_localization.dart';
import 'package:notice_101/core/constants/translation_keys.dart';

/// Turns a date into "2 h ago", "Yesterday" or a weekday, in the app language.
String formatNoticeTime(DateTime published, {DateTime? now, String? locale}) {
  final current = now ?? DateTime.now();
  final diff = current.difference(published);

  if (diff.inMinutes < 60) {
    return TKeys.timeMinAgo.tr(args: ['${diff.inMinutes.clamp(1, 59)}']);
  }
  if (diff.inHours < 24) {
    return TKeys.timeHourAgo.tr(args: ['${diff.inHours}']);
  }
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(published.year, published.month, published.day);
  if (today.difference(day).inDays == 1) return TKeys.timeYesterday.tr();
  return DateFormat('EEE', locale).format(published);
}
