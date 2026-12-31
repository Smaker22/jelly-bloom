import 'package:material_ui/material_ui.dart';

import '../../features/coming_soon/coming_soon_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/levels/level_select_screen.dart';
import '../../features/splash/splash_screen.dart';

/// Every screen's address lives here, so adding a screen is a one-place change.
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const levels = '/levels';
  static const dailyRewards = '/daily-rewards';
  static const shop = '/shop';
  static const settings = '/settings';

  static Map<String, WidgetBuilder> get table => {
        splash: (_) => const SplashScreen(),
        home: (_) => const HomeScreen(),
        levels: (_) => const LevelSelectScreen(),
        dailyRewards: (_) =>
            const ComingSoonScreen(title: 'Daily Rewards', phase: 4),
        shop: (_) => const ComingSoonScreen(title: 'Coin Shop', phase: 5),
        settings: (_) => const ComingSoonScreen(title: 'Settings', phase: 3),
      };
}
