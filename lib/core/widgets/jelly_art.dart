import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../game/jelly_type.dart';
import '../theme/app_colors.dart';

/// The six jelly characters, drawn in code. Each has its own shape and face,
/// so they can be told apart without relying on colour.
class JellyArt extends StatelessWidget {
  const JellyArt({
    super.key,
    required this.type,
    this.size = 100,
    this.blink = false,
    this.happy = false,
    this.look = 0,
  });

  final bool blink;
  final bool happy;

  /// -1 looks left, 1 looks right.
  final int look;

  final JellyType type;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _JellyPainter(type, blink, happy, look),
      );
}

const _white = Color(0xFFFFFFFF);

/// (light, main, deep) for each jelly.
const _shades = [
  (Color(0xFFFF9BB5), Color(0xFFFF1F5E), Color(0xFFA80036)), // red
  (Color(0xFF8FE3FF), Color(0xFF0A8CFF), Color(0xFF0344A8)), // blue
  (Color(0xFFB8FF8A), Color(0xFF1FCC3C), Color(0xFF06701F)), // green
  (Color(0xFFFFD27A), Color(0xFFFF7A00), Color(0xFFAD3D00)), // orange
  (Color(0xFFE7A8FF), Color(0xFF9B22F2), Color(0xFF4B0890)), // purple
  (Color(0xFFFFF59A), Color(0xFFFFC400), Color(0xFFC06A00)), // gold
];

class _JellyPainter extends CustomPainter {
  const _JellyPainter(this.type, this.blink, this.happy, this.look);

  final JellyType type;
  final bool blink;
  final bool happy;
  final int look;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn on a 100 x 100 sheet, then scaled.
    canvas.scale(size.width / 100, size.height / 100);
    final (light, main, deep) = _shades[type.index];
    final body = _body();

    canvas.drawOval(const Rect.fromLTWH(16, 86, 68, 11),
        Paint()..color = deep.withValues(alpha: 0.22));

    if (type == JellyType.mint) _leaves(canvas);

    const bounds = Rect.fromLTWH(5, 8, 90, 86);
    canvas.drawPath(
      body,
      Paint()
        ..shader = (type == JellyType.rainbow
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF7BAA),
                  Color(0xFFFFB15C),
                  Color(0xFFFFE45C),
                  Color(0xFF66DDA0),
                  Color(0xFF65B8FF),
                  Color(0xFFB07CFF),
                ],
              ).createShader(bounds)
            : RadialGradient(
                center: const Alignment(-0.35, -0.5),
                radius: 0.95,
                colors: [light, main, deep],
                stops: const [0, 0.55, 1],
              ).createShader(bounds)),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = type == JellyType.rainbow ? const Color(0xFF8A55C8) : deep,
    );

    switch (type) {
      case JellyType.baby:
        // A curl of hair.
        canvas.drawPath(
            Path()
              ..moveTo(50, 14)
              ..cubicTo(46, 0, 66, 0, 58, 9),
            _line(deep, 4));
      case JellyType.bubble:
        for (final (x, y, r) in const [
          (73.0, 40.0, 7.0),
          (24.0, 72.0, 5.0),
          (68.0, 79.0, 3.5),
        ]) {
          canvas.drawCircle(
              Offset(x, y), r, Paint()..color = _white.withValues(alpha: 0.45));
          canvas.drawCircle(Offset(x, y), r, _line(_white, 1.5));
        }
      case JellyType.mint:
        break;
      case JellyType.peach:
        canvas.drawPath(
            Path()
              ..moveTo(50, 24)
              ..quadraticBezierTo(49, 12, 54, 6),
            _line(const Color(0xFF8A5A32), 4));
        canvas.drawPath(
            Path()
              ..moveTo(53, 14)
              ..quadraticBezierTo(68, 0, 80, 12)
              ..quadraticBezierTo(66, 22, 53, 14),
            Paint()..color = const Color(0xFF55C07A));
      case JellyType.crystal:
        canvas.drawPath(
            Path()
              ..moveTo(8, 40)
              ..lineTo(30, 34)
              ..lineTo(70, 34)
              ..lineTo(92, 40)
              ..moveTo(30, 12)
              ..lineTo(30, 34)
              ..lineTo(24, 86)
              ..moveTo(70, 12)
              ..lineTo(70, 34)
              ..lineTo(76, 86),
            _line(_white.withValues(alpha: 0.65), 2));
        _sparkle(canvas, const Offset(82, 18), 9);
      case JellyType.rainbow:
        _sparkle(canvas, const Offset(86, 18), 11);
        _sparkle(canvas, const Offset(14, 26), 7);
    }

    // Light bouncing back off the bottom edge gives a wet, glassy look.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawOval(
        const Rect.fromLTWH(18, 78, 64, 20),
        Paint()
          ..color = light.withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.restore();

    // Glossy highlight.
    canvas.save();
    canvas.translate(31, 31);
    canvas.rotate(-0.6);
    canvas.drawOval(const Rect.fromLTWH(-13, -7, 26, 14),
        Paint()..color = _white.withValues(alpha: 0.9));
    canvas.restore();
    canvas.drawCircle(const Offset(22, 45), 3.2,
        Paint()..color = _white.withValues(alpha: 0.7));

    _face(canvas);
  }

  Path _body() {
    switch (type) {
      case JellyType.baby:
        return Path()
          ..moveTo(50, 14)
          ..cubicTo(84, 14, 94, 42, 93, 64)
          ..cubicTo(92, 88, 75, 92, 50, 92)
          ..cubicTo(25, 92, 8, 88, 7, 64)
          ..cubicTo(6, 42, 16, 14, 50, 14)
          ..close();
      case JellyType.bubble:
        return Path()..addOval(const Rect.fromLTWH(8, 9, 84, 84));
      case JellyType.mint:
        return Path()
          ..moveTo(50, 12)
          ..cubicTo(60, 28, 92, 40, 92, 64)
          ..cubicTo(92, 84, 73, 92, 50, 92)
          ..cubicTo(27, 92, 8, 84, 8, 64)
          ..cubicTo(8, 40, 40, 28, 50, 12)
          ..close();
      case JellyType.peach:
        return Path()
          ..moveTo(50, 25)
          ..cubicTo(72, 6, 96, 26, 93, 55)
          ..cubicTo(90, 80, 68, 93, 50, 93)
          ..cubicTo(32, 93, 10, 80, 7, 55)
          ..cubicTo(4, 26, 28, 6, 50, 25)
          ..close();
      case JellyType.crystal:
        return Path()
          ..moveTo(30, 12)
          ..lineTo(70, 12)
          ..lineTo(92, 40)
          ..lineTo(84, 80)
          ..quadraticBezierTo(80, 92, 66, 92)
          ..lineTo(34, 92)
          ..quadraticBezierTo(20, 92, 16, 80)
          ..lineTo(8, 40)
          ..close();
      case JellyType.rainbow:
        // A plump five-pointed star.
        final path = Path();
        const c = Offset(50, 54);
        Offset at(double angle, double r) =>
            c + Offset(math.cos(angle), math.sin(angle)) * r;
        const step = math.pi / 5;
        const top = -math.pi / 2;
        path.moveTo(at(top - step, 35).dx, at(top - step, 35).dy);
        for (var i = 0; i < 5; i++) {
          final tip = at(top + i * 2 * step, 56);
          final dip = at(top + i * 2 * step + step, 35);
          path.quadraticBezierTo(tip.dx, tip.dy, dip.dx, dip.dy);
        }
        return path..close();
    }
  }

  void _leaves(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFF189B70);
    canvas.drawPath(
        Path()
          ..moveTo(50, 16)
          ..quadraticBezierTo(30, 14, 26, 0)
          ..quadraticBezierTo(46, 0, 50, 16),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(50, 16)
          ..quadraticBezierTo(70, 14, 74, 0)
          ..quadraticBezierTo(54, 0, 50, 16),
        paint);
  }

  void _face(Canvas canvas) {
    final ink = Paint()..color = AppColors.ink;
    void eye(double x) {
      if (blink) {
        canvas.drawLine(
            Offset(x - 6, 57), Offset(x + 6, 57), _line(AppColors.ink, 3.5));
        return;
      }
      x += look * 2.5;
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 57), width: 11, height: 14), ink);
      canvas.drawCircle(Offset(x - 1.8, 53.5), 2.8, Paint()..color = _white);
    }

    void happyEye(double x) => canvas.drawPath(
        Path()
          ..moveTo(x - 7, 59)
          ..quadraticBezierTo(x, 49, x + 7, 59),
        _line(AppColors.ink, 3.5));

    void smile() => canvas.drawPath(
        Path()
          ..moveTo(43, 68)
          ..quadraticBezierTo(50, 76, 57, 68),
        _line(AppColors.ink, 3.5));

    void openSmile(double left, double bottom) => canvas.drawPath(
        Path()
          ..moveTo(left, 67)
          ..quadraticBezierTo(50, bottom, 100 - left, 67)
          ..close(),
        ink);

    for (final x in const [23.0, 77.0]) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 68), width: 13, height: 8),
          Paint()..color = const Color(0x55FFFFFF));
    }

    // Delighted: closed smiling eyes and a wide open mouth.
    if (happy) {
      happyEye(36);
      happyEye(64);
      openSmile(39, 87);
      return;
    }

    switch (type) {
      case JellyType.baby:
        eye(36);
        eye(64);
        smile();
      case JellyType.bubble:
        eye(36);
        eye(64);
        canvas.drawOval(
            Rect.fromCenter(
                center: const Offset(50, 72), width: 9, height: 11),
            ink);
      case JellyType.mint:
        happyEye(36);
        happyEye(64);
        smile();
      case JellyType.peach:
        eye(36);
        happyEye(64);
        smile();
      case JellyType.crystal:
        eye(36);
        eye(64);
        openSmile(42, 82);
      case JellyType.rainbow:
        happyEye(37);
        happyEye(63);
        openSmile(40, 84);
    }
  }

  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  static void _sparkle(Canvas canvas, Offset c, double r) {
    canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r),
        Paint()..color = _white);
  }

  @override
  bool shouldRepaint(_JellyPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.blink != blink ||
      oldDelegate.happy != happy ||
      oldDelegate.look != look;
}
