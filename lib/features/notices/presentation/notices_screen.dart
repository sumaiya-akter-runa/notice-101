import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = context.locale == AppLocales.bn;
    final lang = context.locale.languageCode;
    final async = ref.watch(noticesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(TKeys.title.tr()),
        actions: [
          TextButton(
            onPressed: () =>
                context.setLocale(isBangla ? AppLocales.en : AppLocales.bn),
            child: Text(isBangla ? 'EN' : 'বাংলা'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(TKeys.errorTitle.tr())),
        data: (state) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: state.visible.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final notice = state.visible[index];
            final controller = ref.read(noticesControllerProvider.notifier);
            return NoticeCard(
              notice: notice,
              languageCode: lang,
              expanded: state.expandedIds.contains(notice.id),
              onTap: () {
                controller.toggleExpanded(notice.id);
                controller.markAsRead(notice.id);
              },
            );
          },
        ),
      ),
    );
  }
}
