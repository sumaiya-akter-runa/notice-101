import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_motion.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/category_icon.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_time.dart';
import 'package:url_launcher/url_launcher.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.languageCode,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final String languageCode;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unread = !notice.isRead;
    final duration = AppMotion.resolve(context, AppMotion.normal);

    final titleStyle = textTheme.titleMedium!.copyWith(
      fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
      color: unread ? scheme.onSurface : colors.mutedText,
    );
    final metaStyle = textTheme.bodySmall!.copyWith(color: colors.mutedText);

    final time = formatNoticeTime(notice.publishedAt, locale: languageCode);

    return Semantics(
      button: true,
      label: unread
          ? '${TKeys.badgeNew.tr()}, ${notice.title(languageCode)}'
          : notice.title(languageCode),
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.curve,
        decoration: BoxDecoration(
          color: unread ? colors.unreadSurface : colors.readSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Signal 1: a bar on the left edge (shape, not just colour).
                  AnimatedContainer(
                    duration: duration,
                    width: unread ? 4 : 0,
                    color: scheme.primary,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Opacity(
                            opacity: unread ? 1 : 0.5,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: colors.unreadSurface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Icon(
                                iconForCategory(notice.category),
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: duration,
                                  style: titleStyle,
                                  child: Text(notice.title(languageCode)),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '$time · ${_categoryLabel()}',
                                  style: metaStyle,
                                ),
                                AnimatedSize(
                                  duration: duration,
                                  curve: AppMotion.curve,
                                  alignment: Alignment.topLeft,
                                  child: expanded
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.md,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                notice.body(languageCode),
                                                style: textTheme.bodyMedium,
                                              ),
                                              if (notice.hasLink) ...[
                                                const SizedBox(
                                                  height: AppSpacing.md,
                                                ),
                                                ActionChip(
                                                  avatar: const Icon(
                                                    Icons.attach_file,
                                                    size: 18,
                                                  ),
                                                  label: Text(
                                                    TKeys.openLink.tr(),
                                                  ),
                                                  onPressed: () => launchUrl(
                                                    Uri.parse(notice.link!),
                                                    mode: LaunchMode
                                                        .externalApplication,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        )
                                      : const SizedBox(width: double.infinity),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Signal 2: a text badge, readable without colour.
                              AnimatedSwitcher(
                                duration: duration,
                                child: unread
                                    ? Text(
                                        TKeys.badgeNew.tr(),
                                        key: const ValueKey('new'),
                                        style: textTheme.labelLarge!.copyWith(
                                          color: colors.accentText,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    : const SizedBox(
                                        key: ValueKey('read'),
                                        height: 20,
                                      ),
                              ),
                              AnimatedRotation(
                                turns: expanded ? 0.5 : 0,
                                duration: duration,
                                child: Icon(
                                  Icons.expand_more,
                                  color: colors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _categoryLabel() => switch (notice.category.name) {
    'exams' => TKeys.catExams.tr(),
    'classes' => TKeys.catClasses.tr(),
    _ => TKeys.catGeneral.tr(),
  };
}
