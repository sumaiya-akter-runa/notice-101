import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/core/constants/translation_keys.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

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
      body: Center(child: Text(TKeys.emptyTitle.tr())),
    );
  }
}
