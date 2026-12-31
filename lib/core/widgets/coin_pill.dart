import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$coins Jelly Coins',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xD9FFFFFF),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on, color: Color(0xFFE5A800)),
            const SizedBox(width: 6),
            Text(
              '$coins',
              style: const TextStyle(
                  color: AppColors.ink, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
