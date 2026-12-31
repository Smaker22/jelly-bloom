import 'jelly_type.dart';

/// One level's rules. Set either [targetScore] or [targetJelly].
class Level {
  const Level({
    required this.number,
    required this.moves,
    this.targetScore,
    this.targetJelly,
    this.bubblePercent = 0,
    this.seed = 1,
  }) : assert((targetScore == null) != (targetJelly == null));

  final int number;
  final int moves;
  final int? targetScore;
  final JellyType? targetJelly;

  /// Chance (0-100) that the next jelly is a Bubble instead of a Baby.
  final int bubblePercent;

  /// Same seed, same jelly order.
  final int seed;

  String get goal => targetJelly != null
      ? 'Make a ${targetJelly!.label}'
      : 'Score $targetScore points';
}
