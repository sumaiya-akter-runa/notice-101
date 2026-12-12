import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/theme_mode_controller.dart';

/// One menu for language and theme, so the app bar stays uncluttered.
class SettingsMenu extends ConsumerWidget {
  const SettingsMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale;
    final mode = ref.watch(themeModeControllerProvider);
    final headerStyle = Theme.of(context).textTheme.labelMedium;

    PopupMenuItem<Object> header(String text) => PopupMenuItem<Object>(
      enabled: false,
      height: 32,
      child: Text(text, style: headerStyle),
    );

    CheckedPopupMenuItem<Object> option(
      Object value,
      bool checked,
      String label,
    ) => CheckedPopupMenuItem<Object>(
      value: value,
      checked: checked,
      child: Text(label),
    );

    return PopupMenuButton<Object>(
      tooltip: TKeys.settings.tr(),
      icon: const Icon(Icons.tune),
      onSelected: (value) {
        if (value is Locale) context.setLocale(value);
        if (value is ThemeMode) {
          ref.read(themeModeControllerProvider.notifier).set(value);
        }
      },
      itemBuilder: (_) => [
        header(TKeys.language.tr()),
        option(AppLocales.en, locale == AppLocales.en, TKeys.langEn.tr()),
        option(AppLocales.bn, locale == AppLocales.bn, TKeys.langBn.tr()),
        const PopupMenuDivider(),
        header(TKeys.theme.tr()),
        option(
          ThemeMode.system,
          mode == ThemeMode.system,
          TKeys.themeSystem.tr(),
        ),
        option(ThemeMode.light, mode == ThemeMode.light, TKeys.themeLight.tr()),
        option(ThemeMode.dark, mode == ThemeMode.dark, TKeys.themeDark.tr()),
      ],
    );
  }
}
