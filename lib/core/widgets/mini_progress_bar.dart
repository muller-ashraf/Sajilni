import 'package:flutter/material.dart';
import 'package:sajilni/core/theme/app_colors.dart';

class MiniProgressBar extends StatelessWidget {
  const MiniProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primaryLight,
    this.width = 64,
  });

  final double value;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final safeValue =
        (value.isNaN || value.isInfinite) ? 0.0 : value.clamp(0.0, 1.0);

    return SizedBox(
      width: width,
      height: 6,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Stack(
          children: [
            const ColoredBox(color: AppColors.borderMuted),
            FractionallySizedBox(
              widthFactor: safeValue,
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
