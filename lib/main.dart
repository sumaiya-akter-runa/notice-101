import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/constants/app_locales.dart';
import 'package:notice_101/features/notices/data/local/read_state_store.dart';
import 'package:notice_101/features/notices/data/mock/mock_failures.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notice_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // TEMPORARY: forces the first load to fail so the error state can be seen.
  // Delete this line after checking.
  MockFailures.failNextLoad.value = true;

  // Swap this Dio (mock adapter) for a real one to go live.
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.local'))
    ..httpClientAdapter = MockNoticeAdapter();

  final repository = NoticeRepositoryImpl(
    dio: dio,
    store: ReadStateStore(prefs),
  );

  runApp(
    ProviderScope(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.path,
        fallbackLocale: AppLocales.en,
        child: const NoticeApp(),
      ),
    ),
  );
}
