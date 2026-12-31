import 'jelly_type.dart';
import 'level.dart';

enum GameStatus { playing, won, lost }

/// What happened after a tap.
class MoveResult {
  const MoveResult({
    required this.valid,
    this.points = 0,
    this.merges = 0,
  });

  final bool valid;
  final int points;

  /// 0 = no merge, 2 or more = a cascade.
  final int merges;
}

/// The rules of one game. Pure Dart, so it is easy to test.
class GameState {
  GameState(this.level, {List<JellyType?>? board})
      : assert(board == null || board.length == size * size),
        _board = board == null
            ? List<JellyType?>.filled(size * size, null)
            : List.of(board),
        _seed = level.seed == 0 ? 1 : level.seed,
        movesLeft = level.moves {
    next = _draw();
  }

  static const size = 5;

  /// How many connected jellies are needed to merge.
  static const groupSize = 3;

  final Level level;
  final List<JellyType?> _board;
  int _seed;

  late JellyType next;
  int movesLeft;
  int score = 0;
  GameStatus status = GameStatus.playing;

  JellyType? _best;

  JellyType? cell(int index) => _board[index];

  // A tiny random generator that behaves the same on phones and the web.
  JellyType _draw() {
    var x = _seed;
    x = (x ^ (x << 13)) & 0xFFFFFFFF;
    x = x ^ (x >> 17);
    x = (x ^ (x << 5)) & 0xFFFFFFFF;
    _seed = x;
    return (x >> 8) % 100 < level.bubblePercent
        ? JellyType.bubble
        : JellyType.baby;
  }

  /// Places the next jelly. An invalid tap changes nothing.
  MoveResult place(int index) {
    if (status != GameStatus.playing ||
        index < 0 ||
        index >= _board.length ||
        _board[index] != null) {
      return const MoveResult(valid: false);
    }

    _board[index] = next;
    movesLeft--;

    var points = 0;
    var merges = 0;
    // Only the cell just changed can form a new group, so cascade from it.
    while (_board[index] != null) {
      final type = _board[index]!;
      final group = connected(index);
      if (group.length < groupSize) break;

      merges++;
      for (final i in group) {
        _board[i] = null;
      }
      final upgraded = type.next;
      if (upgraded == null) {
        // Rainbow Bloom: the group bursts and frees its cells.
        points += group.length * 100 * merges;
      } else {
        _board[index] = upgraded;
        points += group.length * 10 * type.level * merges;
        if (_best == null || upgraded.level > _best!.level) _best = upgraded;
      }
    }

    score += points;
    _updateStatus();
    if (status == GameStatus.playing) next = _draw();
    return MoveResult(valid: true, points: points, merges: merges);
  }

  /// Cells joined to [start] up, down, left or right with the same jelly.
  Set<int> connected(int start) {
    final type = _board[start];
    if (type == null) return {};
    final found = {start};
    final queue = [start];
    while (queue.isNotEmpty) {
      final i = queue.removeLast();
      final row = i ~/ size, col = i % size;
      for (final n in [
        if (row > 0) i - size,
        if (row < size - 1) i + size,
        if (col > 0) i - 1,
        if (col < size - 1) i + 1,
      ]) {
        if (_board[n] == type && found.add(n)) queue.add(n);
      }
    }
    return found;
  }

  void _updateStatus() {
    final target = level.targetJelly;
    final reached = target != null
        ? _best != null && _best!.level >= target.level
        : score >= level.targetScore!;
    // Winning is checked first, so a goal met on the last move counts.
    if (reached) {
      status = GameStatus.won;
    } else if (movesLeft <= 0 || !_board.contains(null)) {
      status = GameStatus.lost;
    }
  }
}
