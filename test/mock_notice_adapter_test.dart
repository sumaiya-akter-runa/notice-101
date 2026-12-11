import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/mock/mock_failures.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Dio dio;

  setUp(() {
    MockFailures.reset();
    dio = Dio(BaseOptions(baseUrl: 'https://mock.local'))
      ..httpClientAdapter = MockNoticeAdapter(delay: Duration.zero);
  });

  test('GET /notices returns 12 notices', () async {
    final res = await dio.get<Map<String, dynamic>>('/notices');
    expect((res.data!['notices'] as List).length, 12);
  });

  test('marking one notice read changes the next GET', () async {
    await dio.post<Map<String, dynamic>>('/notices/n_001/read');
    final res = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': 'unread'},
    );
    expect((res.data!['notices'] as List).length, 5);
  });

  test('a failure switch fails once and then recovers', () async {
    MockFailures.failNextSave.value = true;
    await expectLater(
      dio.post<Map<String, dynamic>>('/notices/n_001/read'),
      throwsA(isA<DioException>()),
    );
    final ok = await dio.post<Map<String, dynamic>>('/notices/n_001/read');
    expect(ok.data!['is_read'], true);
  });
}
