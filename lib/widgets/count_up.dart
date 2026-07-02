import 'dart:math';
import 'package:flutter/material.dart';

class CountUp extends StatefulWidget {
  final double targetValue;
  final TextStyle? style;
  final String Function(double value) formatter;
  final Duration duration;
  final int startDelayMs;

  const CountUp({
    super.key,
    required this.targetValue,
    this.style,
    this.formatter = _defaultFormatter,
    this.duration = const Duration(milliseconds: 800),
    this.startDelayMs = 250,
  });

  static String _defaultFormatter(double v) => v.toStringAsFixed(0);

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.addListener(() => setState(() {}));
    final extra = Random().nextInt(100);
    Future.delayed(Duration(milliseconds: widget.startDelayMs + extra), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void didUpdateWidget(CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetValue != widget.targetValue) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.targetValue * _animation.value;
    return Text(
      widget.formatter(current),
      style: widget.style,
    );
  }
}
