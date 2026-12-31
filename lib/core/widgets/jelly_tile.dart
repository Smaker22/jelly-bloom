import 'package:flutter/widgets.dart';

import '../../game/jelly_type.dart';
import '../theme/app_colors.dart';
import 'jelly_blob.dart';

/// A jelly with its level number. Phase 3 gives each one its own look.
class JellyTile extends StatelessWidget {
  const JellyTile({super.key, required this.type, required this.size});

  final JellyType type;
  final double size;

  static const colors = [
    AppColors.cottonPink,
    AppColors.skyBlue,
    AppColors.mint,
    AppColors.peach,
    AppColors.lavender,
    AppColors.butter,
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: type.label,
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          JellyBlob(color: colors[type.index], size: size),
          Text(
            '${type.level}',
            style: TextStyle(
              fontSize: size * 0.2,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
