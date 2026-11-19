// Compatibility for the existing prescription confirmation presentation.
import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiParticle {
  double x;
  double y;
  final double size;
  final Color color;
  final double speed;
  double rotation;
  final double rotationSpeed;
  final double swayAmplitude;
  final double swaySpeed;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.speed,
    required this.rotation,
    required this.rotationSpeed,
    required this.swayAmplitude,
    required this.swaySpeed,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double progress;

  ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      // Update position
      final currentY = particle.y + progress * particle.speed * 2;
      if (currentY > 1.2) continue;

      final sway =
          sin(progress * particle.swaySpeed * 2 * pi) * particle.swayAmplitude;
      final currentX = particle.x + sway;
      final currentRotation =
          particle.rotation + progress * particle.rotationSpeed * 4 * pi;

      // Draw particle
      final paint = Paint()
        ..color = particle.color.withValues(alpha: (1 - currentY).clamp(0, 1))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(currentX * size.width, currentY * size.height);
      canvas.rotate(currentRotation);

      // Draw rectangle confetti
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 0.6,
        ),
        Radius.circular(2),
      );
      canvas.drawRRect(rect, paint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) => true;
}
