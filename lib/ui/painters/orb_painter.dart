import 'dart:math';
import 'package:flutter/material.dart';

class OrbPainter extends CustomPainter {
  final double animationValue;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  OrbPainter({
    required this.animationValue,
    required this.primaryColor,
    required this.accentColor,
    this.intensity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = min(size.width, size.height) * 0.25;

    // Outer glow
    for (int i = 3; i >= 0; i--) {
      final glowRadius = baseRadius +
          (i * 12 * intensity) +
          sin(animationValue * 2 * pi + i * 0.8) * 8 * intensity;
      final paint = Paint()
        ..color = primaryColor.withValues(alpha: 0.05 + (0.03 * (3 - i)))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(center, glowRadius, paint);
    }

    // Wave rings
    for (int i = 0; i < 3; i++) {
      final waveOffset =
          sin(animationValue * 2 * pi + i * (2 * pi / 3)) * 6 * intensity;
      final radius = baseRadius - 10 + waveOffset + (i * 4);
      final paint = Paint()
        ..color = Color.lerp(primaryColor, accentColor, i / 3.0)!
            .withValues(alpha: 0.15 + (0.1 * intensity))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, radius, paint);
    }

    // Core orb gradient
    final gradient = RadialGradient(
      colors: [
        accentColor.withValues(alpha: 0.6 + 0.2 * intensity),
        primaryColor.withValues(alpha: 0.4 + 0.2 * intensity),
        primaryColor.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final coreRadius = baseRadius * (0.6 + 0.1 * sin(animationValue * 2 * pi));
    final rect = Rect.fromCircle(center: center, radius: coreRadius);
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawCircle(center, coreRadius, paint);

    // Bright center dot
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6 + 0.3 * sin(animationValue * 2 * pi))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, 3, dotPaint);
  }

  @override
  bool shouldRepaint(OrbPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.intensity != intensity;
}
