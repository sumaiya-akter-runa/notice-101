import 'package:flutter/foundation.dart';

/// Debug switches. When on, the NEXT matching call fails once, then it resets.
abstract final class MockFailures {
  static final ValueNotifier<bool> failNextLoad = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> failNextSave = ValueNotifier<bool>(false);

  static bool takeLoadFailure() => _take(failNextLoad);

  static bool takeSaveFailure() => _take(failNextSave);

  static bool _take(ValueNotifier<bool> flag) {
    if (!flag.value) return false;
    flag.value = false;
    return true;
  }

  static void reset() {
    failNextLoad.value = false;
    failNextSave.value = false;
  }
}
