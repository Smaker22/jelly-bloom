import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The purple backdrop behind every screen, with drifting bubbles and
/// twinkling stars. They hold still if the phone has animations off.
class BloomBackground extends StatefulWidget {
  const BloomBackground({super.key, required this.child});

  final Widget child;

  @override
  State<BloomBackground> createState() => _BloomBackgroundState();
}

class _BloomBackgroundState extends State<BloomBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B0B4B), Color(0xFF4A128C), Color(0xFF8E1A86)],
        ),
      ),
      // Its own layer, so the moving backdrop does not repaint the game.
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _SkyPainter(_controller)),
          ),
          RepaintBoundary(child: SafeArea(child: widget.child)),
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static const _colors = [
    Color(0xFFFF5FA2),
    Color(0xFF4FC3FF),
    Color(0xFFFFD54F),
    Color(0xFF7CFFB2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    // A fixed seed keeps every bubble in the same lane from frame to frame.
    final random = math.Random(7);

    for (var i = 0; i < 14; i++) {
      final x = random.nextDouble() * size.width;
      final start = random.nextDouble();
      final radius = 8 + random.nextDouble() * 26;
      // Whole numbers of trips, so the loop has no visible jump.
      final trips = 1 + random.nextInt(2);
      final y = (start - t * trips) % 1.0 * (size.height + 80) - 40;
      final sway = math.sin((t * 3 + start) * 2 * math.pi) * 12;
      canvas.drawCircle(
        Offset(x + sway, y),
        radius,
        Paint()..color = _colors[i % _colors.length].withValues(alpha: 0.13),
      );
    }

    for (var i = 0; i < 30; i++) {
      final spot = Offset(random.nextDouble() * size.width,
          random.nextDouble() * size.height);
      final phase = random.nextDouble();
      final glow = math.sin((t * 8 + phase) * 2 * math.pi);
      if (glow <= 0) continue;
      canvas.drawCircle(
        spot,
        1 + glow * 1.6,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: glow * 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}
