import 'jelly_type.dart';
import 'level.dart';

enum GameStatus { playing, won, lost }

typedef Board = List<JellyType?>;

/// One step of a move, with what the screen needs to animate it.
class Frame {
  const Frame(
    this.board, {
    this.swapped = const {},
    this.absorbed = const {},
    this.bursts = const {},
    this.drops = const {},
    this.shuffled = false,
  });

  final Board board;

  /// Cell -> the cell its jelly came from in a swap.
  final Map<int, int> swapped;

  /// Matched cell -> the cell it flew into.
  final Map<int, int> absorbed;

  /// Cells where something new was made or burst.
  final Set<int> bursts;

  /// Cell -> how many rows its jelly fell.
  final Map<int, int> drops;
  final bool shuffled;
}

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

  /// Steps in order: swapped, then "merged" and "fallen" for each wave.
  final List<Frame> frames;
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
    final frames = [
      Frame(board, swapped: {a: b, b: a}),
    ];
    var points = 0;
    var waves = 0;
    var found = matches();
    // The limit is only a safety net against an endless cascade.
    while (found.isNotEmpty && waves < 50) {
      waves++;
      final absorbed = <int, int>{};
      final bursts = <int>{};
      points += _merge(found, [b, a], waves, absorbed, bursts);
      frames.add(Frame(board, absorbed: absorbed, bursts: bursts));
      final drops = _fall();
      frames.add(Frame(board, drops: drops));
      found = matches();
    }

    score += points;
    _updateStatus();
    if (status == GameStatus.playing && findMove() == null) {
      _shuffle();
      frames.add(Frame(board, shuffled: true));
    }
    return MoveResult(
        valid: true, points: points, merges: waves, frames: frames);
  }

  /// Turns each joined group of matched jellies into one higher jelly.
  int _merge(Set<int> found, List<int> swapped, int wave,
      Map<int, int> absorbed, Set<int> bursts) {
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
        bursts.addAll(group);
        for (final i in group) {
          absorbed[i] = i;
        }
      } else {
        // The new jelly appears where the player moved, if it can.
        final spot = swapped.firstWhere(group.contains,
            orElse: () => group[group.length ~/ 2]);
        upgrades[spot] = next;
        bursts.add(spot);
        for (final i in group) {
          absorbed[i] = spot;
        }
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
  Map<int, int> _fall() {
    final drops = <int, int>{};
    for (var col = 0; col < size; col++) {
      var target = size - 1;
      for (var row = size - 1; row >= 0; row--) {
        final type = _board[row * size + col];
        if (type == null) continue;
        _board[row * size + col] = null;
        _board[target * size + col] = type;
        if (target != row) drops[target * size + col] = target - row;
        target--;
      }
      // New jellies all fall the height of the gap.
      final gap = target + 1;
      for (; target >= 0; target--) {
        _board[target * size + col] = _draw();
        drops[target * size + col] = gap;
      }
    }
    return drops;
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
