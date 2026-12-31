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
  late GameState _game = GameState(widget.level);
  String _message = 'Tap an empty spot';

  void _tap(int index) {
    if (_game.status != GameStatus.playing) return;
    setState(() {
      final result = _game.place(index);
      if (!result.valid) {
        HapticFeedback.vibrate();
        _message = 'That spot is taken';
        return;
      }
      HapticFeedback.lightImpact();
      _message = switch (result.merges) {
        0 => 'Nice!',
        1 => 'Merge! +${result.points}',
        _ => 'Cascade x${result.merges}! +${result.points}',
      };
    });
  }

  void _retry() => setState(() {
        _game = GameState(widget.level);
        _message = 'Tap an empty spot';
      });

  void _nextLevel(Level next) => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => GameScreen(level: next)),
      );

  @override
  Widget build(BuildContext context) {
    final level = _game.level;
    // Levels are numbered from 1, so this is the index of the following one.
    final next = level.number < levels.length ? levels[level.number] : null;

    return Scaffold(
      appBar: AppBar(title: Text('Level ${level.number}')),
      body: BloomBackground(
        child: _game.status != GameStatus.playing
            ? ResultView(
                won: _game.status == GameStatus.won,
                score: _game.score,
                onRetry: _retry,
                onNext: next == null ? null : () => _nextLevel(next),
                onLevels: () => Navigator.of(context).pop(),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(level.goal,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Moves ${_game.movesLeft}    Score ${_game.score}',
                        style: const TextStyle(fontSize: 18)),
                    Expanded(child: Center(child: _board())),
                    Text(_message, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Next: ', style: TextStyle(fontSize: 18)),
                        JellyTile(type: _game.next, size: 52),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _board() {
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(box.maxWidth, box.maxHeight);
        final cell = side / GameState.size;
        return SizedBox(
          width: side,
          height: side,
          child: Wrap(
            children: [
              for (var i = 0; i < GameState.size * GameState.size; i++)
                _cell(i, cell.floorToDouble()),
            ],
          ),
        );
      },
    );
  }

  Widget _cell(int index, double size) {
    final type = _game.cell(index);
    return GestureDetector(
      key: ValueKey('cell-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _tap(index),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xB3FFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.lavender),
          ),
          child: type == null
              ? null
              // A new key per jelly type replays the pop when it upgrades.
              : TweenAnimationBuilder<double>(
                  key: ValueKey(type),
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Center(
                    child: JellyTile(type: type, size: size * 0.75),
                  ),
                ),
        ),
      ),
    );
  }
}
