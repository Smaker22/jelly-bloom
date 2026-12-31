import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/bloom_background.dart';
import '../../core/widgets/jelly_tile.dart';
import '../../game/game_state.dart';
import '../../game/level.dart';
import '../../game/levels.dart';
import 'result_view.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.level});

  final Level level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const _hint = 'Swipe a jelly to make 3 in a row';
  static const _frameTime = Duration(milliseconds: 220);

  late GameState _game = GameState(widget.level);

  /// What is drawn. It trails the game while a move is animating.
  late Board _shown = _game.board;
  String _message = _hint;
  int? _selected;
  int? _dragFrom;
  Offset _drag = Offset.zero;
  bool _busy = false;

  void _tap(int index) {
    if (_busy) return;
    final from = _selected;
    if (from != null && GameState.adjacent(from, index)) {
      _swap(from, index);
    } else {
      setState(() => _selected = from == index ? null : index);
    }
  }

  void _swipe(Offset delta) {
    final from = _dragFrom;
    if (from == null || _busy) return;
    _drag += delta;
    if (_drag.distance < 18) return;
    _dragFrom = null;
    final sideways = _drag.dx.abs() > _drag.dy.abs();
    final to = sideways
        ? from + (_drag.dx > 0 ? 1 : -1)
        : from + (_drag.dy > 0 ? GameState.size : -GameState.size);
    if (GameState.adjacent(from, to)) _swap(from, to);
  }

  Future<void> _swap(int a, int b) async {
    final result = _game.swap(a, b);
    if (!result.valid) {
      HapticFeedback.vibrate();
      setState(() {
        _selected = null;
        _message = 'No match there';
      });
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _busy = true;
      _selected = null;
      _message = result.merges > 1
          ? 'Cascade x${result.merges}! +${result.points}'
          : 'Merge! +${result.points}';
    });
    for (final frame in result.frames) {
      setState(() => _shown = frame);
      await Future<void>.delayed(_frameTime);
      if (!mounted) return;
    }
    setState(() => _busy = false);
  }

  void _retry() => setState(() {
        _game = GameState(widget.level);
        _shown = _game.board;
        _message = _hint;
        _selected = null;
      });

  void _nextLevel(Level next) => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => GameScreen(level: next)),
      );

  @override
  Widget build(BuildContext context) {
    final level = _game.level;
    // Levels are numbered from 1, so this is the index of the following one.
    final next = level.number < levels.length ? levels[level.number] : null;
    final progress = level.targetJelly == null
        ? 'Score ${_game.score}'
        : 'Made ${_game.made}/${level.targetCount}    Score ${_game.score}';

    return Scaffold(
      appBar: AppBar(title: Text('Level ${level.number}')),
      body: BloomBackground(
        child: !_busy && _game.status != GameStatus.playing
            ? ResultView(
                won: _game.status == GameStatus.won,
                score: _game.score,
                onRetry: _retry,
                onNext: next == null ? null : () => _nextLevel(next),
                onLevels: () => Navigator.of(context).pop(),
              )
            : Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(level.goal,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Moves ${_game.movesLeft}    $progress',
                        style: const TextStyle(fontSize: 18)),
                    Expanded(child: Center(child: _board())),
                    Text(_message, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _board() {
    return LayoutBuilder(
      builder: (context, box) {
        final cell = (math.min(box.maxWidth, box.maxHeight) / GameState.size)
            .floorToDouble();
        return SizedBox(
          width: cell * GameState.size,
          height: cell * GameState.size,
          child: Wrap(
            children: [
              for (var i = 0; i < GameState.cells; i++) _cell(i, cell),
            ],
          ),
        );
      },
    );
  }

  Widget _cell(int index, double size) {
    final type = _shown[index];
    final selected = _selected == index;
    return GestureDetector(
      key: ValueKey('cell-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _tap(index),
      onPanStart: (_) {
        _dragFrom = index;
        _drag = Offset.zero;
      },
      onPanUpdate: (details) => _swipe(details.delta),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(1.5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.butter : const Color(0xB3FFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.lavender,
              width: selected ? 2 : 1,
            ),
          ),
          child: type == null
              ? null
              // A new key replays the pop when the jelly here changes.
              : TweenAnimationBuilder<double>(
                  key: ValueKey(type),
                  tween: Tween(begin: 0.5, end: 1),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Center(
                    child: JellyTile(type: type, size: size * 0.82),
                  ),
                ),
        ),
      ),
    );
  }
}
