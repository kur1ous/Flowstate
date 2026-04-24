
import 'package:flutter/material.dart';

class VesselPainter extends CustomPainter {
  VesselPainter({
    required this.fillPercent,
    required this.colorScheme,
    required this.isDarkMode,
  });

  final double fillPercent;
  final ColorScheme colorScheme;
  final bool isDarkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final vesselRect = Rect.fromLTWH(
      size.width * 0.13,
      size.height * 0.11,
      size.width * 0.74,
      size.height * 0.78,
    );

    final bowlPath = _buildBowlPath(vesselRect);

    _paintShadow(canvas, bowlPath, vesselRect);
    _paintGlassTint(canvas, bowlPath, vesselRect);
    _paintWaterFill(canvas, bowlPath, vesselRect);
    _paintRimHighlights(canvas, bowlPath, vesselRect);
    _paintOutline(canvas, bowlPath, vesselRect);
  }

  Path _buildBowlPath(Rect rect) {
    final centerX = rect.center.dx;
    final topY = rect.top + rect.height * 0.10;
    final bottomY = rect.bottom;

    return Path()
      ..moveTo(rect.left + rect.width * 0.16, topY)
      ..quadraticBezierTo(rect.left, rect.top + rect.height * 0.44, rect.left + rect.width * 0.08, bottomY)
      ..lineTo(rect.right - rect.width * 0.08, bottomY)
      ..quadraticBezierTo(rect.right, rect.top + rect.height * 0.44, rect.right - rect.width * 0.16, topY)
      ..quadraticBezierTo(centerX, rect.top - rect.height * 0.04, rect.left + rect.width * 0.16, topY)
      ..close();
  }

  void _paintShadow(Canvas canvas, Path bowlPath, Rect vesselRect) {
    final shadowPaint = Paint()
      ..color = (isDarkMode ? Colors.black : const Color(0xFF1A3D61))
          .withValues(alpha: isDarkMode ? 0.34 : 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.save();
    canvas.translate(0, vesselRect.height * 0.02);
    canvas.drawPath(bowlPath, shadowPaint);
    canvas.restore();
  }

  void _paintGlassTint(Canvas canvas, Path bowlPath, Rect vesselRect) {
    final glassPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colorScheme.surface.withValues(alpha: isDarkMode ? 0.30 : 0.75),
          colorScheme.surfaceContainerHighest.withValues(alpha: isDarkMode ? 0.20 : 0.52),
        ],
      ).createShader(vesselRect);

    canvas.drawPath(bowlPath, glassPaint);
  }

  void _paintWaterFill(Canvas canvas, Path bowlPath, Rect vesselRect) {
    final clampedFill = fillPercent.clamp(0.0, 1.0);
    if (clampedFill <= 0) {
      return;
    }

    final fillHeight = vesselRect.height * clampedFill;
    final waterRect = Rect.fromLTWH(
      vesselRect.left,
      vesselRect.bottom - fillHeight,
      vesselRect.width,
      fillHeight,
    );

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colorScheme.primary.withValues(alpha: isDarkMode ? 0.62 : 0.55),
          colorScheme.primary.withValues(alpha: isDarkMode ? 0.94 : 0.88),
        ],
      ).createShader(waterRect);

    final meniscusPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: isDarkMode ? 0.28 : 0.36);

    canvas.save();
    canvas.clipPath(bowlPath);
    canvas.drawRect(waterRect, fillPaint);

    final waterTopY = waterRect.top;
    final waterTopPath = Path()
      ..moveTo(vesselRect.left + vesselRect.width * 0.14, waterTopY)
      ..quadraticBezierTo(
        vesselRect.center.dx,
        waterTopY - vesselRect.height * 0.01,
        vesselRect.right - vesselRect.width * 0.14,
        waterTopY,
      );
    canvas.drawPath(waterTopPath, meniscusPaint);
    canvas.restore();
  }

  void _paintRimHighlights(Canvas canvas, Path bowlPath, Rect vesselRect) {
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: isDarkMode ? 0.22 : 0.48);

    final leftHighlight = Path()
      ..moveTo(vesselRect.left + vesselRect.width * 0.24, vesselRect.top + vesselRect.height * 0.15)
      ..quadraticBezierTo(
        vesselRect.left + vesselRect.width * 0.16,
        vesselRect.top + vesselRect.height * 0.37,
        vesselRect.left + vesselRect.width * 0.20,
        vesselRect.top + vesselRect.height * 0.62,
      );

    final rightHighlight = Path()
      ..moveTo(vesselRect.right - vesselRect.width * 0.24, vesselRect.top + vesselRect.height * 0.16)
      ..quadraticBezierTo(
        vesselRect.right - vesselRect.width * 0.15,
        vesselRect.top + vesselRect.height * 0.36,
        vesselRect.right - vesselRect.width * 0.20,
        vesselRect.top + vesselRect.height * 0.58,
      );

    canvas.save();
    canvas.clipPath(bowlPath);
    canvas.drawPath(leftHighlight, rimPaint);
    canvas.drawPath(rightHighlight, rimPaint);
    canvas.restore();
  }

  void _paintOutline(Canvas canvas, Path bowlPath, Rect vesselRect) {
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colorScheme.outline.withValues(alpha: isDarkMode ? 0.75 : 0.82),
          colorScheme.primary.withValues(alpha: isDarkMode ? 0.84 : 0.62),
        ],
      ).createShader(vesselRect);

    canvas.drawPath(bowlPath, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant VesselPainter oldDelegate) {
    return oldDelegate.fillPercent != fillPercent ||
        oldDelegate.isDarkMode != isDarkMode ||
        oldDelegate.colorScheme != colorScheme;
  }
}
