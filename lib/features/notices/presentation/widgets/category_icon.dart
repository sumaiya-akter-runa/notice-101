import 'package:flutter/material.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

IconData iconForCategory(NoticeCategory category) {
  return switch (category) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };
}
