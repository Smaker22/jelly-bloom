import 'jelly_type.dart';

/// One level's rules. Set either [targetScore] or [targetJelly].
class Level {
  const Level({
    required this.number,
    required this.moves,
    this.targetScore,
    this.targetJelly,
    this.targetCount = 1,
    this.seed = 1,
  }) : assert((targetScore == null) != (targetJelly == null));

  final int number;
  final int moves;
  final int? targetScore;
  final JellyType? targetJelly;

  /// How many of [targetJelly] must be made.
  final int targetCount;

  /// Same seed and same swaps give the same game.
  final int seed;

  String get goal => targetJelly != null
      ? 'Make $targetCount ${targetJelly!.label}'
      : 'Score $targetScore points';
}
