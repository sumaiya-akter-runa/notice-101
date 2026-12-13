import 'dart:convert';
import 'dart:io'; // NEW: needed to check the internet connection
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:notice_101/features/notices/data/mock/mock_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_failures.dart';

/// A fake server that plugs into Dio. Read flags live in memory here.
class MockNoticeAdapter implements HttpClientAdapter {
  // NEW: requireInternet parameter
  MockNoticeAdapter({this.delay = kMockDelay, this.requireInternet = false});

  final Duration delay;

  /// NEW: when true, the mock behaves like a real server: no internet, no answer.
  final bool requireInternet;

  List<Map<String, dynamic>>? _notices;

  static final RegExp _readPath = RegExp(r'^/notices/([^/]+)/read$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(delay);

    // NEW: no internet means the "server" cannot be reached
    if (requireInternet && !await _isOnline()) {
      throw _connectionError(options);
    }

    final method = options.method.toUpperCase();
    final path = options.path;

    if (method == 'GET' && path == '/notices') {
      if (MockFailures.takeLoadFailure()) throw _connectionError(options);
      return _getNotices(options);
    }

    if (method == 'POST' && path == '/notices/read-all') {
      if (MockFailures.takeSaveFailure()) throw _connectionError(options);
      return _readAll();
    }

    final match = _readPath.firstMatch(path);
    if (method == 'POST' && match != null) {
      if (MockFailures.takeSaveFailure()) throw _connectionError(options);
      return _readOne(match.group(1)!);
    }

    return _json({'error': 'not_found'}, 404);
  }

  // NEW: checks if the phone can reach the internet
  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<ResponseBody> _getNotices(RequestOptions options) async {
    final all = await _ensureLoaded();
    final unreadOnly = options.queryParameters['filter'] == 'unread';
    var result = unreadOnly
        ? all.where((n) => n['is_read'] == false).toList()
        : List<Map<String, dynamic>>.from(all);
    if (kMockReturnEmpty) result = [];
    return _json({
      'server_time': DateTime.now().toIso8601String(),
      'notices': result,
    });
  }

  Future<ResponseBody> _readOne(String id) async {
    final all = await _ensureLoaded();
    final index = all.indexWhere((n) => n['id'] == id);
    if (index == -1) return _json({'error': 'not_found'}, 404);
    all[index]['is_read'] = true;
    return _json({'id': id, 'is_read': true});
  }

  Future<ResponseBody> _readAll() async {
    final all = await _ensureLoaded();
    var updated = 0;
    for (final n in all) {
      if (n['is_read'] == false) {
        n['is_read'] = true;
        updated++;
      }
    }
    return _json({'updated': updated});
  }

  /// Loads the JSON once and turns `hours_ago` into a real `published_at`.
  Future<List<Map<String, dynamic>>> _ensureLoaded() async {
    final cached = _notices;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString('assets/mock/notices.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final now = DateTime.now();

    final list = (decoded['notices'] as List).map((item) {
      final notice = Map<String, dynamic>.from(item as Map);
      final hours = notice.remove('hours_ago') as int;
      notice['published_at'] = now
          .subtract(Duration(hours: hours))
          .toIso8601String();
      return notice;
    }).toList();

    _notices = list;
    return list;
  }

  DioException _connectionError(RequestOptions options) {
    return DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      error: 'Mock failure',
    );
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
