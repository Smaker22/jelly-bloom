import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/bloom_background.dart';
import '../../core/widgets/jelly_art.dart';
import '../../game/jelly_type.dart';

/// Temporary stand-in for screens that a later phase will build.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.phase});

  final String title;
  final int phase;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
      body: BloomBackground(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const JellyArt(type: JellyType.peach, size: 120),
            const SizedBox(height: 20),
            Text('Coming in Phase $phase',
                style: const TextStyle(fontSize: 20, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }
}
