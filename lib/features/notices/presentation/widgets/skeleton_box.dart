import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

/// A grey rounded block whose brightness gently pulses (a simple shimmer).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    required this.animation,
    this.width,
    this.height = 14,
    this.radius = AppRadius.sm,
    super.key,
  });

  final Animation<double> animation;
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Color.lerp(
              colors.skeletonBase,
              colors.skeletonHighlight,
              animation.value,
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
        );
      },
    );
  }
}
