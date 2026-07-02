import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../core/constants/app_colors.dart';
import 'custom_card.dart';

class NotificationTile extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String message;
  final String date;
  final Color color;
  final bool isRead;
  final VoidCallback? onTap;
  const NotificationTile({super.key, required this.icon, required this.title, required this.message, required this.date, required this.color, this.isRead = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      color: isRead ? null : AppColors.primary.withValues(alpha: 0.03),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: PhosphorIcon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary))),
                  if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                ]),
                const SizedBox(height: 4),
                Text(message, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                Text(date, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
