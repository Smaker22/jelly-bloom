import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The game's main button: a rounded, soft-shadowed pill.
class JellyButton extends StatelessWidget {
  const JellyButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.ink,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle:
              const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          elevation: 4,
          shadowColor: color,
        ),
      ),
    );
  }
}
