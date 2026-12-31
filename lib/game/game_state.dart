import 'jelly_type.dart';
import 'level.dart';

enum GameStatus { playing, won, lost }

typedef Board = List<JellyType?>;

/// What happened after a swap.
class MoveResult {
  const MoveResult({
    required this.valid,
    this.points = 0,
    this.merges = 0,
    this.frames = const [],
  });

  final bool valid;
  final int points;

  /// Number of merge waves. 2 or more = a cascade.
  final int merges;

  /// Board snapshots in order, for the screen to play back:
  /// swapped, then "merged" and "fallen" for each wave.
  final List<Board> frames;
}

/// Swap-and-merge rules. Pure Dart, so it is easy to test.
class GameState {
  GameState(this.level, {Board? board})
      : assert(board == null || board.length == cells),
        _seed = level.seed == 0 ? 1 : level.seed,
        movesLeft = level.moves {
    if (board != null) {
      _board = List.of(board);
    } else {
      _board = List<JellyType?>.filled(cells, null);
      _newBoard();
    }
  }

  static const size = 7;
  static const cells = size * size;

  /// Only these fall from the top. Higher jellies must be merged.
  static const spawnKinds = 5;

  final Level level;
  late final Board _board;
  int _seed;

  int movesLeft;
  int score = 0;

  /// How many of the target jelly have been made.
  int made = 0;
  GameStatus status = GameStatus.playing;

  JellyType? cell(int index) => _board[index];

  Board get board => List.of(_board);

  // A tiny random generator that behaves the same on phones and the web.
  int _random(int max) {
    var x = _seed;
    x = (x ^ (x << 13)) & 0xFFFFFFFF;
    x = x ^ (x >> 17);
    x = (x ^ (x << 5)) & 0xFFFFFFFF;
    _seed = x;
    return (x >> 8) % max;
  }

  JellyType _draw() => JellyType.values[_random(spawnKinds)];

  static bool adjacent(int a, int b) {
    if (a < 0 || b < 0 || a >= cells || b >= cells) return false;
    final rows = (a ~/ size - b ~/ size).abs();
    final cols = (a % size - b % size).abs();
    return rows + cols == 1;
  }

  void _swapCells(int a, int b) {
    final t = _board[a];
    _board[a] = _board[b];
    _board[b] = t;
  }

  /// Every cell that is part of a straight line of 3 or more.
  Set<int> matches() {
    final found = <int>{};
    for (var line = 0; line < size; line++) {
      for (var start = 0; start < size - 2; start++) {
        for (final run in [
          [for (var i = 0; i < 3; i++) line * size + start + i],
          [for (var i = 0; i < 3; i++) (start + i) * size + line],
        ]) {
          final type = _board[run.first];
          if (type != null && run.every((i) => _board[i] == type)) {
            found.addAll(run);
          }
        }
      }
    }
    return found;
  }

  /// A swap that would make a line, or null if there is none.
  (int, int)? findMove() {
    for (var a = 0; a < cells; a++) {
      for (final b in [a + 1, a + size]) {
        if (!adjacent(a, b)) continue;
        _swapCells(a, b);
        final works = matches().isNotEmpty;
        _swapCells(a, b);
        if (works) return (a, b);
      }
    }
    return null;
  }

  /// Swaps two neighbours. A swap that makes no line costs no move.
  MoveResult swap(int a, int b) {
    if (status != GameStatus.playing || !adjacent(a, b)) {
      return const MoveResult(valid: false);
    }
    _swapCells(a, b);
    if (matches().isEmpty) {
      _swapCells(a, b);
      return const MoveResult(valid: false);
    }

    movesLeft--;
    final frames = <Board>[board];
    var points = 0;
    var waves = 0;
    var found = matches();
    // The limit is only a safety net against an endless cascade.
    while (found.isNotEmpty && waves < 50) {
      waves++;
      points += _merge(found, [b, a], waves);
      frames.add(board);
      _fall();
      frames.add(board);
      found = matches();
    }

    score += points;
    _updateStatus();
    if (status == GameStatus.playing && findMove() == null) {
      _shuffle();
      frames.add(board);
    }
    return MoveResult(
        valid: true, points: points, merges: waves, frames: frames);
  }

  /// Turns each joined group of matched jellies into one higher jelly.
  int _merge(Set<int> found, List<int> swapped, int wave) {
    var points = 0;
    final left = Set.of(found);
    final upgrades = <int, JellyType>{};
    final cleared = <int>[];
    while (left.isNotEmpty) {
      final first = left.first;
      final type = _board[first]!;
      left.remove(first);
      final group = [first];
      for (var n = 0; n < group.length; n++) {
        for (final other in left.toList()) {
          if (adjacent(group[n], other) && _board[other] == type) {
            left.remove(other);
            group.add(other);
          }
        }
      }
      group.sort();
      cleared.addAll(group);
      final next = type.next;
      if (next == null) {
        // Rainbow Bloom: the jellies burst.
        points += group.length * 100 * wave;
      } else {
        // The new jelly appears where the player moved, if it can.
        final spot = swapped.firstWhere(group.contains,
            orElse: () => group[group.length ~/ 2]);
        upgrades[spot] = next;
        points += group.length * 10 * type.level * wave;
        if (next == level.targetJelly) made++;
      }
    }
    for (final i in cleared) {
      _board[i] = null;
    }
    upgrades.forEach((i, type) => _board[i] = type);
    return points;
  }

  /// Jellies drop into gaps and new ones arrive from the top.
  void _fall() {
    for (var col = 0; col < size; col++) {
      var target = size - 1;
      for (var row = size - 1; row >= 0; row--) {
        final type = _board[row * size + col];
        if (type == null) continue;
        _board[row * size + col] = null;
        _board[target * size + col] = type;
        target--;
      }
      for (; target >= 0; target--) {
        _board[target * size + col] = _draw();
      }
    }
  }

  void _newBoard() {
    do {
      for (var i = 0; i < cells; i++) {
        do {
          _board[i] = _draw();
        } while (matches().contains(i));
      }
    } while (findMove() == null);
  }

  void _shuffle() {
    for (var attempt = 0; attempt < 200; attempt++) {
      for (var i = cells - 1; i > 0; i--) {
        _swapCells(i, _random(i + 1));
      }
      if (matches().isEmpty && findMove() != null) return;
    }
    _newBoard();
  }

  void _updateStatus() {
    final reached = level.targetJelly != null
        ? made >= level.targetCount
        : score >= level.targetScore!;
    // Winning is checked first, so a goal met on the last move counts.
    if (reached) {
      status = GameStatus.won;
    } else if (movesLeft <= 0) {
      status = GameStatus.lost;
    }
  }
}
