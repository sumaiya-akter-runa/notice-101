import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.path,
      fallbackLocale: AppLocales.en,
      child: const PreviewApp(),
    ),
  );
}

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: TKeys.title.tr(),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const PreviewScreen(),
    );
  }
}

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bn;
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
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(TKeys.markAllRead.tr()),
            Text(TKeys.emptyTitle.tr()),
            Text(TKeys.caughtUpTitle.tr()),
            Text(TKeys.errorTitle.tr()),
          ],
        ),
      ),
    );
  }
}
