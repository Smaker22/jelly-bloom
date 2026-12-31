import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/config/economy_config.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/bloom_background.dart';
import '../../core/widgets/coin_pill.dart';
import '../../core/widgets/jelly_art.dart';
import '../../core/widgets/jelly_button.dart';
import '../../game/jelly_type.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.of(context).pushNamed(route);

    return Scaffold(
      body: BloomBackground(
        // Scrolls on very short screens instead of overflowing.
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Fixed welcome amount until saving arrives in Phase 4.
                        const CoinPill(coins: EconomyConfig.welcomeReward),
                        IconButton.filledTonal(
                          tooltip: 'Settings',
                          onPressed: () => open(AppRoutes.settings),
                          icon: const Icon(Icons.settings),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          FittedBox(
                            child: Text(
                              'Jelly Bloom',
                              style: TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink),
                            ),
                          ),
                          Text('Merge. Bloom. Repeat.',
                              style: TextStyle(
                                  fontSize: 18, color: AppColors.ink)),
                          SizedBox(height: 32),
                          _BouncingJelly(),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        JellyButton(
                          label: 'Play',
                          icon: Icons.play_arrow_rounded,
                          color: AppColors.mint,
                          onPressed: () => open(AppRoutes.levels),
                        ),
                        const SizedBox(height: 14),
                        JellyButton(
                          label: 'Daily Rewards',
                          icon: Icons.card_giftcard,
                          color: AppColors.peach,
                          onPressed: () => open(AppRoutes.dailyRewards),
                        ),
                        const SizedBox(height: 14),
                        JellyButton(
                          label: 'Coin Shop',
                          icon: Icons.storefront,
                          color: AppColors.skyBlue,
                          onPressed: () => open(AppRoutes.shop),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mascot's gentle squish. Stays still if the phone has animations off.
class _BouncingJelly extends StatefulWidget {
  const _BouncingJelly();

  @override
  State<_BouncingJelly> createState() => _BouncingJellyState();
}

class _BouncingJellyState extends State<_BouncingJelly>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: const JellyArt(type: JellyType.baby, size: 150),
      builder: (context, child) {
        final squish = math.sin(_controller.value * 2 * math.pi) * 0.05;
        return Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1 + squish, 1 - squish, 1),
          child: child,
        );
      },
    );
  }
}
