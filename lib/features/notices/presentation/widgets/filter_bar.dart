import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/app_motion.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_state.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    required this.filter,
    required this.category,
    required this.unreadCount,
    required this.onFilterChanged,
    required this.onCategoryChanged,
    super.key,
  });

  final NoticeFilter filter;
  final NoticeCategory? category;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onFilterChanged;
  final ValueChanged<NoticeCategory> onCategoryChanged;

  String _label(NoticeCategory c) => switch (c) {
    NoticeCategory.exams => TKeys.catExams.tr(),
    NoticeCategory.classes => TKeys.catClasses.tr(),
    NoticeCategory.general => TKeys.catGeneral.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.fast);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      // Full width, so the chips always start at the left edge (the same edge
      // as the cards) in every language and whatever the unread count is.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: Text(TKeys.filterAll.tr()),
              selected: filter == NoticeFilter.all,
              onSelected: (_) => onFilterChanged(NoticeFilter.all),
            ),
            ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(TKeys.filterUnread.tr()),
                  const SizedBox(width: AppSpacing.xs),
                  AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      '$unreadCount',
                      key: ValueKey(unreadCount),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              selected: filter == NoticeFilter.unread,
              onSelected: (_) => onFilterChanged(NoticeFilter.unread),
            ),
            for (final c in NoticeCategory.values)
              ChoiceChip(
                label: Text(_label(c)),
                selected: category == c,
                onSelected: (_) => onCategoryChanged(c),
              ),
          ],
        ),
      ),
    );
  }
}
