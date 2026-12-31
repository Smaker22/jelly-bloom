import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/jelly_tile.dart';
import '../../game/game_state.dart';

/// Draws the board and animates one [Frame] of a move at a time.
class BoardView extends StatelessWidget {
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
      child: JellyTile(type: frame.board[i]!, size: cellSize * 0.9),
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
        duration: const Duration(milliseconds: 420),
        builder: (_, t, __) => CustomPaint(painter: _SparklePainter(t)),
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
        onTap: () => onTap(i),
        onPanStart: (_) => onDragStart(i),
        onPanUpdate: (details) => onDragUpdate(details.delta),
      ),
    );
  }
}

/// A ring and flying dots where a merge happens.
class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.t);

  final double t;

  static const _colors = [
    Color(0xFFFF92C2),
    Color(0xFFFFCF3F),
    Color(0xFF6FB9FF),
    Color(0xFF55D6A4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final centre = size.center(Offset.zero);
    canvas.drawCircle(
      centre,
      size.width * (0.3 + t * 0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - t)
        ..color = const Color(0xFFFFFFFF),
    );
    for (var i = 0; i < 10; i++) {
      final angle = i / 10 * 2 * math.pi;
      canvas.drawCircle(
        centre +
            Offset(math.cos(angle), math.sin(angle)) *
                size.width *
                (0.25 + t * 0.85),
        size.width * 0.09 * (1 - t),
        Paint()..color = _colors[i % _colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.t != t;
}
