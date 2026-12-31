import 'package:flutter_test/flutter_test.dart';
import 'package:jelly_bloom/game/game_state.dart';
import 'package:jelly_bloom/game/jelly_type.dart';
import 'package:jelly_bloom/game/level.dart';
import 'package:jelly_bloom/game/levels.dart';

const c = JellyType.crystal;
const r = JellyType.rainbow;

const open = Level(number: 1, moves: 10, targetScore: 100000);

/// A board with no lines of three, with some cells replaced.
GameState game(Map<int, JellyType> jellies, {Level level = open}) => GameState(
      level,
      board: List.generate(
          49, (i) => jellies[i] ?? JellyType.values[(i % 7 + 2 * (i ~/ 7)) % 4]),
    );

void main() {
  test('a new board is full, has no lines and has a move', () {
    for (final level in levels) {
      final g = GameState(level);
      expect(g.board.contains(null), false);
      expect(g.matches().isEmpty, true);
      expect(g.findMove() == null, false);
    }
  });

  test('a swap with no match changes nothing', () {
    final g = game({});
    final before = '${g.board}';
    expect(g.swap(0, 1).valid, false);
    expect('${g.board}', before);
    expect(g.movesLeft, 10);
  });

  test('only neighbours can swap, and rows do not wrap', () {
    expect(GameState.adjacent(0, 1), true);
    expect(GameState.adjacent(0, 7), true);
    expect(GameState.adjacent(0, 8), false);
    expect(GameState.adjacent(6, 7), false);
  });

  test('three in a row merge where the player moved', () {
    final g = game({0: c, 1: c, 9: c});
    final result = g.swap(9, 2);
    expect(result.valid, true);
    final merged = result.frames[1].board;
    expect(merged[2], r);
    expect(merged[0], null);
    expect(merged[1], null);
    expect(g.movesLeft, 9);
    expect(result.points >= 150, true);
    expect(g.board.contains(null), false);
    expect(g.matches().isEmpty, true);
  });

  test('frames say what to animate', () {
    final result = game({0: c, 1: c, 9: c}).swap(9, 2);
    expect(result.frames[0].swapped[2], 9);
    expect(result.frames[1].absorbed[0], 2);
    expect(result.frames[2].drops[0], 1);
  });

  test('matched rainbows burst', () {
    final g = game({0: r, 1: r, 9: r});
    final merged = g.swap(9, 2).frames[1].board;
    expect([merged[0], merged[1], merged[2]], [null, null, null]);
  });

  test('making the target jelly wins, even on the last move', () {
    final g = game({0: c, 1: c, 9: c},
        level: const Level(number: 1, moves: 1, targetJelly: r));
    g.swap(9, 2);
    expect(g.status, GameStatus.won);
  });

  test('running out of moves loses', () {
    final g = game({0: c, 1: c, 9: c},
        level: const Level(number: 1, moves: 1, targetScore: 1000000));
    g.swap(9, 2);
    expect(g.status, GameStatus.lost);
    expect(g.swap(0, 1).valid, false);
  });

  test('the same swaps give the same game', () {
    String play() {
      final g = GameState(levels[3]);
      for (var i = 0; i < 10 && g.status == GameStatus.playing; i++) {
        final (a, b) = g.findMove()!;
        g.swap(a, b);
      }
      return '${g.board} ${g.score}';
    }

    expect(play(), play());
  });
}
