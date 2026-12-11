import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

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
        data: (state) => ListView(
          children: [
            for (final n in state.visible)
              ListTile(
                title: Text(
                  n.title(lang),
                  style: TextStyle(
                    fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w700,
                  ),
                ),
                subtitle: Text(n.body(lang)),
                onTap: () => ref
                    .read(noticesControllerProvider.notifier)
                    .markAsRead(n.id),
              ),
          ],
        ),
      ),
    );
  }
}
