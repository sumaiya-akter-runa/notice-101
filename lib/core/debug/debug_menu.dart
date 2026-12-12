import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/constants/translation_keys.dart';
import 'package:notice_101/features/notices/data/mock/mock_failures.dart';

/// Hidden by default. Show it with:
/// flutter run --dart-define=DEBUG_MENU=true
const bool kShowDebugMenu = bool.fromEnvironment('DEBUG_MENU');

/// Makes the NEXT load or save fail once, then resets.
class DebugMenu extends StatelessWidget {
  const DebugMenu({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode || !kShowDebugMenu) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      icon: const Icon(Icons.bug_report_outlined),
      onSelected: (value) {
        if (value == 'load') MockFailures.failNextLoad.value = true;
        if (value == 'save') MockFailures.failNextSave.value = true;
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'load', child: Text(TKeys.debugFailLoad.tr())),
        PopupMenuItem(value: 'save', child: Text(TKeys.debugFailSave.tr())),
      ],
    );
  }
}
