import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/theme/app_theme.dart';

void main() => runApp(const ThemePreviewApp());

class ThemePreviewApp extends StatelessWidget {
  const ThemePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notice 101',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const ThemePreviewScreen(),
    );
  }
}

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Theme preview')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            _Swatch(
              label: 'Unread card',
              background: colors.unreadSurface,
              foreground: scheme.onSurface,
              bold: true,
            ),
            const SizedBox(height: AppSpacing.md),
            _Swatch(
              label: 'Read card (faded)',
              background: colors.readSurface,
              foreground: colors.mutedText,
            ),
            const SizedBox(height: AppSpacing.md),
            _Swatch(
              label: 'Primary',
              background: scheme.primary,
              foreground: scheme.onPrimary,
              bold: true,
            ),
            const SizedBox(height: AppSpacing.md),
            _Swatch(
              label: 'Error',
              background: scheme.error,
              foreground: scheme.onError,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.background,
    required this.foreground,
    this.bold = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.appColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}
