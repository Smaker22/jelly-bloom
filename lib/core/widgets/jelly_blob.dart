import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// A glossy jelly drawn in code, so it stays sharp on every screen size.
class JellyBlob extends StatelessWidget {
  const JellyBlob({super.key, required this.color, this.size = 100});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _JellyPainter(color),
    );
  }
}

class _JellyPainter extends CustomPainter {
  const _JellyPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final body = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..cubicTo(w * 0.85, h * 0.08, w * 0.96, h * 0.45, w * 0.95, h * 0.68)
      ..cubicTo(w * 0.94, h * 0.90, w * 0.78, h * 0.94, w * 0.5, h * 0.94)
      ..cubicTo(w * 0.22, h * 0.94, w * 0.06, h * 0.90, w * 0.05, h * 0.68)
      ..cubicTo(w * 0.04, h * 0.45, w * 0.15, h * 0.08, w * 0.5, h * 0.08)
      ..close();

    canvas.drawShadow(body, color, w * 0.05, true);
    canvas.drawPath(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.5),
          radius: 0.9,
          colors: [
            Color.lerp(color, const Color(0xFFFFFFFF), 0.6)!,
            color,
            Color.lerp(color, AppColors.ink, 0.15)!,
          ],
          stops: const [0, 0.6, 1],
        ).createShader(Offset.zero & size),
    );

    // Gloss highlight.
    canvas.drawOval(
      Rect.fromLTWH(w * 0.22, h * 0.18, w * 0.22, h * 0.13),
      Paint()..color = const Color(0xB3FFFFFF),
    );

    // Face.
    final ink = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(w * 0.37, h * 0.57), w * 0.045, ink);
    canvas.drawCircle(Offset(w * 0.63, h * 0.57), w * 0.045, ink);
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.63), width: w * 0.14, height: h * 0.11),
      0.2,
      2.74,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.025,
    );
  }

  @override
  bool shouldRepaint(_JellyPainter oldDelegate) => oldDelegate.color != color;
}
