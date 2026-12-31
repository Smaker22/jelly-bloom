import 'package:flutter/widgets.dart';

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
          colors: [Color(0xFF1B0B4B), Color(0xFF4A128C), Color(0xFF8E1A86)],
        ),
      ),
      child: SizedBox.expand(child: SafeArea(child: child)),
    );
  }
}
