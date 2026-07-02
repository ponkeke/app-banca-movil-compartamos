import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../core/constants/app_colors.dart';
import 'gradient_button.dart';

class EmptyState extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final String? actionRoute;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.actionRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: PhosphorIcon(icon, size: 36, color: AppColors.primary.withValues(alpha: 0.4)),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null && actionRoute != null) ...[
              const SizedBox(height: 24),
              GradientButton(
                label: actionLabel!,
                icon: PhosphorIconsRegular.plusCircle,
                width: 220,
                onPressed: () => context.push(actionRoute!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
