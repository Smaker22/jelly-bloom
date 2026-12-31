import 'jelly_type.dart';
import 'level.dart';

/// Starter levels. Phase 4 grows this to 30.
const levels = <Level>[
  Level(number: 1, moves: 8, targetJelly: JellyType.bubble, seed: 11),
  Level(number: 2, moves: 18, targetScore: 150, seed: 22),
  Level(number: 3, moves: 24, targetJelly: JellyType.mint, seed: 33),
  Level(
      number: 4,
      moves: 30,
      targetScore: 450,
      bubblePercent: 15,
      seed: 44),
  Level(
      number: 5,
      moves: 40,
      targetJelly: JellyType.peach,
      bubblePercent: 20,
      seed: 55),
];
