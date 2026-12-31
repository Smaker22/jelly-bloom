import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/widgets/bloom_background.dart';
import '../../core/widgets/jelly_art.dart';
import '../../game/jelly_type.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(milliseconds: 1500);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.duration, () {
      if (mounted) Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: BloomBackground(
        child: Center(
          child: JellyArt(type: JellyType.crystal, size: 160),
        ),
      ),
    );
  }
}
