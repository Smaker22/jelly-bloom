import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/jelly_tile.dart';
import '../../game/game_state.dart';

/// Draws the board and animates one [Frame] of a move at a time.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.frame,
    required this.previous,
    required this.tick,
    required this.selected,
    required this.cellSize,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onPress,
    this.wave = 0,
    this.excited = false,
  });

  final Frame frame;

  /// The board before this frame, needed to draw jellies being absorbed.
  final Board previous;

  /// Changes with every frame, which restarts the animations.
  final int tick;
  final int? selected;
  final double cellSize;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onDragStart;
  final ValueChanged<Offset> onDragUpdate;

  /// A finger has just landed on a jelly.
  final VoidCallback onPress;

  /// Which wave of a cascade this is, from 1. Later waves burst bigger.
  final int wave;

  /// During a cascade every jelly cheers.
  final bool excited;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView>
    with SingleTickerProviderStateMixin {
  static const _steps = 60;

  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..addListener(() => _step.value = (_life.value * _steps).floor());

  /// Changes ten times a second, which is plenty for blinking.
  final _step = ValueNotifier<int>(0);
  int? _pressed;

  Frame get frame => widget.frame;
  Board get previous => widget.previous;
  int get tick => widget.tick;
  int? get selected => widget.selected;
  double get cellSize => widget.cellSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _life.stop();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _step.dispose();
    super.dispose();
  }

  /// A jelly that blinks and glances about, each at its own moment.
  Widget _alive(int i) {
    final happy = widget.excited || frame.bursts.contains(i);
    return ValueListenableBuilder<int>(
      valueListenable: _step,
      builder: (_, step, _) {
        final mine = (step + i * 23) % _steps;
        return JellyTile(
          type: frame.board[i]!,
          size: cellSize * 0.9,
          happy: happy,
          blink: mine < 2,
          look: mine > 20 && mine < 30
              ? -1
              : mine > 34 && mine < 44
                  ? 1
                  : 0,
        );
      },
    );
  }

  void _release() {
    if (_pressed != null) setState(() => _pressed = null);
  }

  Offset _position(int i) => Offset(
      (i % GameState.size) * cellSize, (i ~/ GameState.size) * cellSize);

  @override
  Widget build(BuildContext context) {
    final side = cellSize * GameState.size;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < GameState.cells; i++) _background(i),
          // Jellies are clipped so new ones slide in from the top edge.
          Positioned.fill(
            child: ClipRect(
              child: Stack(
                children: [
                  for (var i = 0; i < GameState.cells; i++)
                    if (frame.board[i] != null) _jelly(i),
                ],
              ),
            ),
          ),
          for (final entry in frame.absorbed.entries)
            _absorbed(entry.key, entry.value),
          for (final spot in frame.bursts) _sparkles(spot),
          for (var i = 0; i < GameState.cells; i++) _touchArea(i),
        ],
      ),
    );
  }

  Widget _background(int i) {
    final isSelected = selected == i;
    return Positioned(
      left: _position(i).dx + 1.5,
      top: _position(i).dy + 1.5,
      width: cellSize - 3,
      height: cellSize - 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isSelected ? AppColors.butter : const Color(0x59000000),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.white : const Color(0x33FFFFFF),
            width: isSelected ? 2 : 1,
          ),
        ),
      ),
    );
  }

  Widget _jelly(int i) {
    Widget child = Center(
      // Squashes under the finger and springs back.
      child: AnimatedScale(
        scale: _pressed == i ? 0.78 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.elasticOut,
        child: _alive(i),
      ),
    );
    final from = frame.swapped[i];
    final drop = frame.drops[i];

    if (from != null) {
      child = _animate(i, 180, Curves.easeInOut, child, (t, c) {
        return Transform.translate(
            offset: (_position(from) - _position(i)) * (1 - t), child: c);
      });
    } else if (drop != null) {
      child = _animate(i, 320, Curves.linear, child, (t, c) {
        // Fall, then squash and spring back on landing.
        final fall = Curves.easeIn.transform(math.min(1, t / 0.7));
        final squash =
            t > 0.7 ? math.sin((t - 0.7) / 0.3 * math.pi) * 0.18 : 0.0;
        return Transform.translate(
          offset: Offset(0, -drop * cellSize * (1 - fall)),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1 + squash, 1 - squash, 1),
            child: c,
          ),
        );
      });
    } else if (frame.bursts.contains(i) || frame.shuffled) {
      child = _animate(i, 320, Curves.easeOutBack, child,
          (t, c) => Transform.scale(scale: 0.4 + 0.6 * t, child: c));
    } else if (selected == i) {
      child = _animate(i, 500, Curves.linear, child, (t, c) {
        final wobble = math.sin(t * math.pi * 4) * 0.12 * (1 - t);
        return Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1 + wobble, 1 - wobble, 1),
          child: c,
        );
      });
    }

    return Positioned(
      key: ValueKey('jelly-$i'),
      left: _position(i).dx,
      top: _position(i).dy,
      width: cellSize,
      height: cellSize,
      child: child,
    );
  }

  Widget _animate(int i, int ms, Curve curve, Widget child,
      Widget Function(double, Widget) build) {
    return TweenAnimationBuilder<double>(
      key: ValueKey((tick, i)),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: ms),
      curve: curve,
      builder: (_, t, c) => build(t, c!),
      child: child,
    );
  }

  /// A matched jelly flying into the new one and shrinking away.
  Widget _absorbed(int from, int into) {
    return Positioned(
      key: ValueKey('gone-$tick-$from'),
      left: _position(from).dx,
      top: _position(from).dy,
      width: cellSize,
      height: cellSize,
      child: _animate(
        from,
        260,
        Curves.easeInBack,
        Center(
          child: JellyTile(type: previous[from]!, size: cellSize * 0.9),
        ),
        (t, c) => Transform.translate(
          offset: (_position(into) - _position(from)) * t,
          child: Opacity(
            opacity: (1 - t).clamp(0, 1).toDouble(),
            child: Transform.scale(
                scale: (1 - t * 0.6).clamp(0, 1.3).toDouble(), child: c),
          ),
        ),
      ),
    );
  }

  Widget _sparkles(int spot) {
    return Positioned(
      key: ValueKey('spark-$tick-$spot'),
      left: _position(spot).dx,
      top: _position(spot).dy,
      width: cellSize,
      height: cellSize,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 520),
        builder: (_, t, _) =>
            CustomPaint(painter: _SparklePainter(t, widget.wave)),
      ),
    );
  }

  Widget _touchArea(int i) {
    return Positioned(
      left: _position(i).dx,
      top: _position(i).dy,
      width: cellSize,
      height: cellSize,
      child: GestureDetector(
        key: ValueKey('cell-$i'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          setState(() => _pressed = i);
          widget.onPress();
        },
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        onTap: () => widget.onTap(i),
        onPanStart: (_) => widget.onDragStart(i),
        onPanUpdate: (details) => widget.onDragUpdate(details.delta),
        onPanEnd: (_) => _release(),
      ),
    );
  }
}

/// A ring, flying drops and stars where a merge happens.
class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.t, this.wave);

  final double t;
  final int wave;

  static const _colors = [
    Color(0xFFFF5FA2),
    Color(0xFFFFD54F),
    Color(0xFF4FC3FF),
    Color(0xFF7CFFB2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final centre = size.center(Offset.zero);
    final power = 1 + math.min(wave, 4) * 0.25;
    final fade = 1 - t;

    canvas.drawCircle(
      centre,
      size.width * (0.3 + t * 0.8 * power),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * fade
        ..color = const Color(0xFFFFFFFF).withValues(alpha: fade),
    );

    final drops = 8 + math.min(wave, 4) * 4;
    for (var i = 0; i < drops; i++) {
      final angle = i / drops * 2 * math.pi;
      final reach = size.width * (0.25 + t * (i.isEven ? 1.3 : 0.85) * power);
      final at = centre +
          Offset(math.cos(angle), math.sin(angle)) * reach +
          // Drops fall as they slow down.
          Offset(0, t * t * size.width * 0.5);
      final paint = Paint()..color = _colors[i % _colors.length];
      final r = size.width * 0.13 * fade;
      if (i.isEven) {
        canvas.drawPath(_star(at, r * 1.4, angle + t * 5), paint);
      } else {
        canvas.drawCircle(at, r, paint);
      }
    }
  }

  Path _star(Offset c, double r, double turn) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = turn + i * math.pi / 5;
      final d = i.isEven ? r : r * 0.45;
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.wave != wave;
}
