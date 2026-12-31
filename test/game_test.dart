import 'package:flutter_test/flutter_test.dart';
import 'package:jelly_bloom/game/game_state.dart';
import 'package:jelly_bloom/game/jelly_type.dart';
import 'package:jelly_bloom/game/level.dart';
import 'package:jelly_bloom/game/levels.dart';

const b = JellyType.baby;
const u = JellyType.bubble;
const m = JellyType.mint;
const r = JellyType.rainbow;

const open = Level(number: 1, moves: 10, targetScore: 100000);

GameState game(Map<int, JellyType> jellies, {Level level = open}) =>
    GameState(level, board: List.generate(25, (i) => jellies[i]));

void main() {
  test('two jellies do not merge', () {
    final g = game({0: b});
    final result = g.place(1);
    expect(result.merges, 0);
    expect(g.cell(0), b);
    expect(g.cell(1), b);
  });

  test('three merge into the cell just placed', () {
    final g = game({0: b, 2: b});
    final result = g.place(1);
    expect(result.points, 30);
    expect(g.cell(1), u);
    expect(g.cell(0), null);
    expect(g.cell(2), null);
  });

  test('a group bigger than three merges completely', () {
    final g = game({0: b, 2: b, 6: b});
    expect(g.place(1).points, 40);
    expect([g.cell(0), g.cell(2), g.cell(6)], [null, null, null]);
  });

  test('diagonals do not connect', () {
    final g = game({0: b, 12: b});
    expect(g.place(6).merges, 0);
  });

  test('rows do not wrap around', () {
    final g = game({3: b, 4: b});
    expect(g.place(5).merges, 0);
  });

  test('merges cascade and score more', () {
    final g = game({0: b, 2: b, 6: u, 11: u});
    final result = g.place(1);
    expect(result.merges, 2);
    expect(result.points, 30 + 120);
    expect(g.cell(1), m);
  });

  test('three rainbows burst', () {
    final g = GameState(
      const Level(number: 1, moves: 5, targetScore: 100000),
      board: List.generate(25, (i) => i == 0 || i == 2 ? r : null),
    )..next = r;
    expect(g.place(1).points, 300);
    expect(g.cell(1), null);
  });

  test('an occupied or outside cell costs no move', () {
    final g = game({0: b});
    expect(g.place(0).valid, false);
    expect(g.place(-1).valid, false);
    expect(g.place(25).valid, false);
    expect(g.movesLeft, 10);
  });

  test('running out of moves loses', () {
    final g = game({}, level: const Level(number: 1, moves: 1, targetScore: 99));
    g.place(0);
    expect(g.status, GameStatus.lost);
    expect(g.place(1).valid, false);
  });

  test('reaching the goal on the last move wins', () {
    final g = game({0: b, 1: b},
        level: const Level(number: 1, moves: 1, targetJelly: u));
    g.place(2);
    expect(g.status, GameStatus.won);
  });

  test('a full board loses', () {
    final g = game({for (var i = 0; i < 24; i++) i: i.isEven ? m : r});
    g.place(24);
    expect(g.status, GameStatus.lost);
  });

  test('the same level gives the same jellies', () {
    String play() {
      final g = GameState(levels[4]);
      final seen = <JellyType>[];
      for (var i = 0; i < 25 && g.status == GameStatus.playing; i++) {
        seen.add(g.next);
        g.place(i);
      }
      return '$seen ${g.score}';
    }

    expect(play(), play());
  });
}
