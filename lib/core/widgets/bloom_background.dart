import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// The soft pastel gradient behind every screen.
class BloomBackground extends StatelessWidget {
  const BloomBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6DDFF), Color(0xFFFFE3EF), Color(0xFFFFF4D6)],
        ),
      ),
      child: SizedBox.expand(child: SafeArea(child: child)),
    );
  }
}
