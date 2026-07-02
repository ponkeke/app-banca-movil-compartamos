import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isLight;

  const AppLogo({super.key, this.size = 120, this.showText = true, this.isLight = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.people_alt_rounded,
                size: size * 0.48,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              Icon(
                Icons.favorite_rounded,
                size: size * 0.38,
                color: Colors.white,
              ),
              Positioned(
                right: size * 0.18,
                bottom: size * 0.18,
                child: Icon(
                  Icons.star_rounded,
                  size: size * 0.14,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
        if (showText) ...[
          SizedBox(height: size * 0.08),
          Text(
            'Compartamos',
            style: TextStyle(
              color: isLight ? AppColors.primary : Colors.white,
              fontSize: size * 0.16,
              fontWeight: FontWeight.w800,
              letterSpacing: size * 0.025,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Clientes',
            style: TextStyle(
              color: isLight ? AppColors.textSecondary : Colors.white70,
              fontSize: size * 0.09,
              fontWeight: FontWeight.w500,
              letterSpacing: size * 0.04,
            ),
          ),
        ],
      ],
    );
  }
}
