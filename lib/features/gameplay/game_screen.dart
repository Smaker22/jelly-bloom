import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/sfx.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/bloom_background.dart';
import '../../game/game_state.dart';
import '../../game/level.dart';
import '../../game/levels.dart';
import 'board_view.dart';
import 'result_view.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.level});

  final Level level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  /// Drives the shake and flash of a merge.
  late final AnimationController _impact = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  /// The cascade wave being shown, from 1. Zero between merges.
  int _wave = 0;

  @override
  void dispose() {
    _impact.dispose();
    super.dispose();
  }

  /// Bigger cascades earn bigger praise; each pair takes turns.
  static const _cheers = [
    [Sound.wow, Sound.sweet],
    [Sound.amazing, Sound.awesome],
    [Sound.marvelous, Sound.fantastic],
  ];

  static const _phrases = {
    Sound.wow: 'Woohoo! Wow!',
    Sound.sweet: 'Oh, so sweet!',
    Sound.amazing: 'That is amazing!',
    Sound.awesome: 'Super awesome!',
    Sound.marvelous: 'Simply marvelous!!',
    Sound.fantastic: 'Absolutely fantastic!!',
  };

  int _matches = 0;
  String? _cheer;
  static const _hint = 'Swipe a jelly to make 3 in a row';

  late GameState _game = GameState(widget.level);

  /// What is drawn. It trails the game while a move is animating.
  late Frame _frame = Frame(_game.board);
  late Board _previous = _game.board;
  int _tick = 0;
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
      Sfx.play(Sound.nomatch);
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
          ? 'Boom! ${result.merges}x cascade blasts in +${result.points}!'
          : 'Jellies smashed together! +${result.points}!';
    });
    final cheer =
        _cheers[math.min(result.merges, _cheers.length) - 1][_matches++ % 2];
    var wave = 0;
    for (final frame in result.frames) {
      if (frame.swapped.isNotEmpty) Sfx.play(Sound.swap);
      if (frame.bursts.isNotEmpty) {
        // Each wave of a cascade sounds higher.
        Sfx.play([Sound.merge1, Sound.merge2, Sound.merge3][math.min(wave, 2)]);
        wave >= 1
            ? HapticFeedback.heavyImpact()
            : HapticFeedback.mediumImpact();
        if (wave == 0) {
          Sfx.play(cheer);
          _cheer = _phrases[cheer];
        }
        wave++;
        if (!MediaQuery.disableAnimationsOf(context)) {
          _impact.forward(from: 0);
        }
      }
      setState(() {
        _wave = wave;
        _previous = _frame.board;
        _frame = frame;
        _tick++;
      });
      await Future<void>.delayed(Duration(
          milliseconds: frame.swapped.isNotEmpty
              ? 200
              : frame.drops.isNotEmpty
                  ? 340
                  : 300));
      if (!mounted) return;
    }
    if (_game.status != GameStatus.playing) {
      Sfx.play(_game.status == GameStatus.won ? Sound.win : Sound.lose);
    }
    setState(() {
      _busy = false;
      _wave = 0;
    });
  }

  void _retry() => setState(() {
        _game = GameState(widget.level);
        _frame = Frame(_game.board);
        _previous = _game.board;
        _tick++;
        _cheer = null;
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
      appBar: AppBar(
        title: Text('Level ${level.number}'),
        actions: [
          IconButton(
            tooltip: Sfx.muted ? 'Turn sound on' : 'Turn sound off',
            onPressed: () => setState(() => Sfx.muted = !Sfx.muted),
            icon: Icon(Sfx.muted ? Icons.volume_off : Icons.volume_up),
          ),
        ],
      ),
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
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _shaken(_board()),
                          if (_cheer != null) _cheerBanner(_cheer!),
                        ],
                      ),
                    ),
                    Text(_message, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }

  /// Shakes and flashes the board; cascades hit harder.
  Widget _shaken(Widget board) {
    return AnimatedBuilder(
      animation: _impact,
      child: board,
      builder: (_, child) {
        final left = _impact.isAnimating ? 1 - _impact.value : 0.0;
        final strength = math.min(_wave, 4) * 3.0;
        return Transform.translate(
          offset: Offset(
              math.sin(_impact.value * math.pi * 8) * strength * left, 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              child!,
              if (left > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color:
                          Colors.white.withValues(alpha: 0.22 * left * left),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// The word that pops up over the board and fades away.
  Widget _cheerBanner(String word) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_matches),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        builder: (_, t, child) => Opacity(
          opacity: t < 0.7 ? 1 : (1 - t) / 0.3,
          child: Transform.scale(
            scale: 0.5 + 0.5 * Curves.easeOutBack.transform(math.min(1, t * 3)),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
          word,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: AppColors.butter,
            shadows: [
              Shadow(color: Colors.black, blurRadius: 12),
              Shadow(color: AppColors.cottonPink, offset: Offset(0, 4)),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _board() {
    return LayoutBuilder(
      builder: (context, box) => BoardView(
        frame: _frame,
        previous: _previous,
        tick: _tick,
        selected: _selected,
        cellSize: (math.min(box.maxWidth, box.maxHeight) / GameState.size)
            .floorToDouble(),
        onTap: _tap,
        onDragStart: (index) {
          _dragFrom = index;
          _drag = Offset.zero;
        },
        onDragUpdate: _swipe,
        onPress: () => Sfx.play(Sound.tap),
        wave: _wave,
        excited: _wave > 1,
      ),
    );
  }
}
