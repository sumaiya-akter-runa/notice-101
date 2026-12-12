import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/debug/debug_menu.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_state.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_message.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = context.locale == AppLocales.bn;
    final lang = context.locale.languageCode;
    final async = ref.watch(noticesControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final hasUnread = (async.value?.unreadCount ?? 0) > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(TKeys.title.tr()),
        actions: [
          const DebugMenu(),
          TextButton(
            onPressed: hasUnread ? () => _markAll(context, ref) : null,
            child: Text(TKeys.markAllRead.tr()),
          ),
          TextButton(
            onPressed: () =>
                context.setLocale(isBangla ? AppLocales.en : AppLocales.bn),
            child: Text(isBangla ? 'EN' : 'বাংলা'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const NoticesSkeleton(),
        error: (e, _) => StateMessage(
          icon: Icons.warning_amber_rounded,
          iconColor: scheme.error,
          iconBackground: scheme.error.withValues(alpha: 0.12),
          title: TKeys.errorTitle.tr(),
          body: TKeys.errorBody.tr(),
          actionLabel: TKeys.retry.tr(),
          onAction: () => ref.invalidate(noticesControllerProvider),
        ),
        data: (state) {
          if (state.notices.isEmpty) {
            return _scrollableMessage(
              ref,
              StateMessage(
                icon: Icons.campaign_outlined,
                title: TKeys.emptyTitle.tr(),
                body: TKeys.emptyBody.tr(),
              ),
            );
          }
          final controller = ref.read(noticesControllerProvider.notifier);
          return Column(
            children: [
              FilterBar(
                filter: state.filter,
                category: state.category,
                unreadCount: state.unreadCount,
                onFilterChanged: controller.setFilter,
                onCategoryChanged: controller.setCategory,
              ),
              Expanded(
                child: state.visible.isEmpty
                    ? _scrollableMessage(
                        ref,
                        StateMessage(
                          icon: Icons.check_circle_outline,
                          title: TKeys.caughtUpTitle.tr(),
                          body: TKeys.caughtUpBody.tr(),
                        ),
                      )
                    : _list(context, ref, state, lang),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    NoticesState state,
    String lang,
  ) {
    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: state.visible.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final notice = state.visible[index];
          return NoticeCard(
            notice: notice,
            languageCode: lang,
            expanded: state.expandedIds.contains(notice.id),
            onTap: () => _open(context, ref, notice.id),
          );
        },
      ),
    );
  }

  Widget _scrollableMessage(WidgetRef ref, Widget message) {
    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: constraints.maxHeight, child: message),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, String id) async {
    final controller = ref.read(noticesControllerProvider.notifier);
    controller.toggleExpanded(id);
    final ok = await controller.markAsRead(id);
    if (ok || !context.mounted) return;
    _showSaveFailed(context, () => _retryOne(context, ref, id));
  }

  Future<void> _retryOne(BuildContext context, WidgetRef ref, String id) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(id);
    if (ok || !context.mounted) return;
    _showSaveFailed(context, () => _retryOne(context, ref, id));
  }

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();
    if (ok || !context.mounted) return;
    _showSaveFailed(context, () => _markAll(context, ref));
  }

  void _showSaveFailed(BuildContext context, VoidCallback onRetry) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(TKeys.saveFailed.tr()),
          action: SnackBarAction(label: TKeys.retry.tr(), onPressed: onRetry),
        ),
      );
  }

  Future<void> _refresh(WidgetRef ref) async {
    try {
      await ref.read(noticesControllerProvider.notifier).reload();
    } catch (_) {
      // Old data stays on screen; a failed refresh must not show a raw error.
    }
  }
}
