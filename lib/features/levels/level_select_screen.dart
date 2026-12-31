import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/bloom_background.dart';
import '../../game/levels.dart';
import '../gameplay/game_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Levels')),
      body: BloomBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final level in levels)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.lavender,
                    child: Text('${level.number}'),
                  ),
                  title: Text('Level ${level.number}'),
                  subtitle: Text('${level.goal} · ${level.moves} moves'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GameScreen(level: level),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
