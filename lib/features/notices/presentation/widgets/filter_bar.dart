import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/app_motion.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_state.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    required this.filter,
    required this.unreadCount,
    required this.onChanged,
    super.key,
  });

  final NoticeFilter filter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onChanged;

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
      child: Wrap(
        spacing: AppSpacing.sm,
        children: [
          ChoiceChip(
            label: Text(TKeys.filterAll.tr()),
            selected: filter == NoticeFilter.all,
            onSelected: (_) => onChanged(NoticeFilter.all),
          ),
          ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(TKeys.filterUnread.tr()),
                const SizedBox(width: AppSpacing.xs),
                // Count animates when it changes.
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
            onSelected: (_) => onChanged(NoticeFilter.unread),
          ),
        ],
      ),
    );
  }
}
