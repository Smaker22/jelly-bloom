import 'jelly_type.dart';
import 'level.dart';

/// Starter levels. Phase 4 grows this to 30.
const levels = <Level>[
  Level(number: 1, moves: 8, targetScore: 1000, seed: 11),
  Level(number: 2, moves: 10, targetScore: 1400, seed: 22),
  Level(
      number: 3,
      moves: 11,
      targetJelly: JellyType.rainbow,
      targetCount: 5,
      seed: 33),
  Level(number: 4, moves: 15, targetScore: 5000, seed: 44),
  Level(
      number: 5,
      moves: 15,
      targetJelly: JellyType.rainbow,
      targetCount: 6,
      seed: 55),
];
