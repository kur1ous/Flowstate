import 'dart:ui';

import 'package:flutter/material.dart';

import 'vessel_painter.dart';

class VesselWidget extends StatefulWidget {
  const VesselWidget({
    super.key,
    required this.fillPercent,
    required this.completedCount,
    required this.sessionsPerVessel,
  });

  final double fillPercent;
  final int completedCount;
  final int sessionsPerVessel;

  @override
  State<VesselWidget> createState() => _VesselWidgetState();
}

class _VesselWidgetState extends State<VesselWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  double _fromFill = 0.0;
  double _toFill = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _toFill = _clampFill(widget.fillPercent);
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant VesselWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextFill = _clampFill(widget.fillPercent);
    if (nextFill == _toFill) {
      return;
    }

    _fromFill = _currentFill;
    _toFill = nextFill;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _currentFill =>
      lerpDouble(_fromFill, _toFill, _curve.value) ?? _toFill;

  double _clampFill(double value) => value.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: AnimatedBuilder(
            animation: _curve,
            builder: (context, _) {
              return CustomPaint(
                painter: VesselPainter(
                  fillPercent: _currentFill,
                  colorScheme: theme.colorScheme,
                  isDarkMode: theme.brightness == Brightness.dark,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${(_toFill * 100).round()}% full',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.completedCount} of ${widget.sessionsPerVessel} sessions',
          style: textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
