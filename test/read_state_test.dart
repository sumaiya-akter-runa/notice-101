import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/local/read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('read ids survive a new store instance (simulated restart)', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ReadStateStore(await SharedPreferences.getInstance());
    await first.add('n_001');
    await first.addAll(['n_002', 'n_003']);

    final second = ReadStateStore(await SharedPreferences.getInstance());
    expect(second.load(), {'n_001', 'n_002', 'n_003'});

    await second.remove('n_002');
    expect(second.load(), {'n_001', 'n_003'});
  });
}
