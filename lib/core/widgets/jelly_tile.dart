import 'package:flutter/widgets.dart';

import '../../game/jelly_type.dart';
import '../theme/app_colors.dart';
import 'jelly_art.dart';

/// A jelly on the board, with a small level badge.
class JellyTile extends StatelessWidget {
  const JellyTile({super.key, required this.type, required this.size});

  final JellyType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: type.label,
      excludeSemantics: true,
      child: Stack(
        children: [
          JellyArt(type: type, size: size),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Color(0xE6FFFFFF), shape: BoxShape.circle),
              child: Text(
                '${type.level}',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * 0.2,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
