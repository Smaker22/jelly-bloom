// Draws screenshots for review: flutter test tool/shot_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelly_bloom/core/theme/app_theme.dart';
import 'package:jelly_bloom/features/gameplay/game_screen.dart';
import 'package:jelly_bloom/game/levels.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('game screen', (tester) async {
    final fonts = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto');
    for (final name in ['Roboto-Regular.ttf', 'Roboto-Black.ttf']) {
      final file = File('$fonts/$name');
      if (file.existsSync()) {
        loader.addFont(
            Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
    }
    await loader.load();

    tester.view.physicalSize = const Size(780, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: GameScreen(level: levels[3]),
    ));
    await tester.pump(const Duration(seconds: 1));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('shot.png'));
  });
}
