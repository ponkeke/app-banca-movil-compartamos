import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LabelChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;
  const LabelChip({super.key, required this.label, required this.color, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: filled ? Colors.white : color)),
    );
  }
}
