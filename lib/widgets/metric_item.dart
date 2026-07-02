import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class MetricItem extends StatefulWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  final bool glass;
  final String? subtitle;

  const MetricItem({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.glass = false,
    this.subtitle,
  });

  @override
  State<MetricItem> createState() => _MetricItemState();
}

class _MetricItemState extends State<MetricItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    Future.delayed(Duration(milliseconds: 200 + Random().nextInt(250)), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content = Container(
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.color.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(widget.icon, color: widget.color, size: 16),
          ),
          const SizedBox(height: 8),
          Text('${widget.value}',
            style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w700, color: widget.color, height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(widget.label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? const Color(0xFF8E8E93) : AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 2),
            Text(widget.subtitle!,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? const Color(0xFF8E8E93) : AppColors.textTertiary,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );

    if (widget.glass) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 16),
                ),
                const SizedBox(height: 8),
                Text('${widget.value}',
                  style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: widget.color, height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(widget.label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF8E8E93) : AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(widget.subtitle!,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? const Color(0xFF8E8E93) : AppColors.textTertiary,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: content,
      ),
    );
  }
}
