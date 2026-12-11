import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

abstract final class NoticeDto {
  static Notice fromJson(Map<String, dynamic> json, {required bool isRead}) {
    return Notice(
      id: json['id'] as String,
      category: NoticeCategory.fromKey(json['category'] as String),
      titleEn: json['title_en'] as String,
      titleBn: json['title_bn'] as String,
      bodyEn: json['body_en'] as String,
      bodyBn: json['body_bn'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
      isRead: isRead,
      link: json['link'] as String?,
    );
  }
}
