import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/jelly_art.dart';
import '../../core/widgets/jelly_button.dart';
import '../../game/jelly_type.dart';

/// The Level Completed and Game Over screens.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.won,
    required this.score,
    required this.onRetry,
    required this.onNext,
    required this.onLevels,
  });

  final bool won;
  final int score;
  final VoidCallback onRetry;

  /// Null after the last level.
  final VoidCallback? onNext;
  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            JellyArt(type: won ? JellyType.rainbow : JellyType.bubble, size: 130),
            const SizedBox(height: 16),
            Text(won ? 'Level Completed!' : 'Game Over',
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w900)),
            Text('Score $score', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 28),
            if (won && onNext != null) ...[
              JellyButton(
                label: 'Next Level',
                icon: Icons.arrow_forward_rounded,
                color: AppColors.mint,
                onPressed: onNext!,
              ),
              const SizedBox(height: 14),
            ],
            JellyButton(
              label: won ? 'Play Again' : 'Try Again',
              icon: Icons.replay_rounded,
              color: AppColors.peach,
              onPressed: onRetry,
            ),
            const SizedBox(height: 14),
            JellyButton(
              label: 'Levels',
              icon: Icons.grid_view_rounded,
              color: AppColors.skyBlue,
              onPressed: onLevels,
            ),
          ],
        ),
      ),
    );
  }
}
