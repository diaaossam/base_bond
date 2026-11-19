import 'dart:math' as math;
import 'package:flutter/material.dart';

/// One finite, deterministic flourish. No particle loops or delayed callbacks.
class OrderSuccessSeal extends StatelessWidget {
  final double progress;
  const OrderSuccessSeal({super.key, required this.progress});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        width: 126,
        height: 126,
        child: CustomPaint(
          painter: _SealPainter(
            progress: progress,
            primary: c.primary,
            accent: c.secondary,
            surface: c.surfaceContainer,
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  final double progress;
  final Color primary, accent, surface;
  final bool dark;
  _SealPainter({
    required this.progress,
    required this.primary,
    required this.accent,
    required this.surface,
    required this.dark,
  });
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 150, size.height / 150);
    const center = Offset(75, 75);
    final t = Curves.easeOutCubic.transform(progress.clamp(0, 1));
    canvas.drawCircle(
      center,
      68,
      Paint()..color = primary.withValues(alpha: .045),
    );
    canvas.drawCircle(
      center,
      58,
      Paint()
        ..color = primary.withValues(alpha: .11)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 58),
      -math.pi / 2,
      t * math.pi * 1.38,
      false,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(.86 + .14 * t);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawCircle(
      center + const Offset(0, 5),
      43,
      Paint()
        ..color = primary.withValues(alpha: .12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawCircle(
      center,
      43,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary,
            Color.lerp(primary, dark ? surface : const Color(0xFF170A32), .25)!,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 43)),
    );
    canvas.drawCircle(
      center,
      35,
      Paint()
        ..color = Colors.white.withValues(alpha: .16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final path = Path()
      ..moveTo(56, 75)
      ..lineTo(69, 88)
      ..lineTo(95, 61);
    final metric = path.computeMetrics().first;
    final checkProgress = ((progress - .22) / .58).clamp(0.0, 1.0);
    canvas.drawPath(
      metric.extractPath(
        0,
        metric.length * Curves.easeOutCubic.transform(checkProgress),
      ),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
    final fade = ((progress - .35) / .65).clamp(0.0, 1.0);
    for (final (angle, length) in [(0.0, 5.0), (2.5, 3.0), (4.3, 4.0)]) {
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * (65 + 5 * fade);
      final paint = Paint()
        ..color = primary.withValues(alpha: .5 * fade)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        point - Offset(length, 0),
        point + Offset(length, 0),
        paint,
      );
      canvas.drawLine(
        point - Offset(0, length),
        point + Offset(0, length),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SealPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      primary != oldDelegate.primary ||
      accent != oldDelegate.accent ||
      surface != oldDelegate.surface ||
      dark != oldDelegate.dark;
}
