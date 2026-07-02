import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CreditProgress extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  const CreditProgress({super.key, required this.value, this.height = 8, this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        backgroundColor: AppColors.divider,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.primary),
      ),
    );
  }
}
