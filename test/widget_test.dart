import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelly_bloom/app.dart';
import 'package:jelly_bloom/features/splash/splash_screen.dart';
import 'package:jelly_bloom/game/game_state.dart';
import 'package:jelly_bloom/game/levels.dart';

void main() {
  // The mascot animates forever, so use pump() here, never pumpAndSettle().
  Future<void> openHome(WidgetTester tester) async {
    await tester.pumpWidget(const JellyBloomApp());
    await tester.pump(SplashScreen.duration);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('splash leads to the home screen', (tester) async {
    await openHome(tester);
    expect(find.text('Jelly Bloom'), findsOneWidget);
    expect(find.text('Merge. Bloom. Repeat.'), findsOneWidget);
    expect(find.text('500'), findsOneWidget);
  });

  testWidgets('Play opens the levels screen', (tester) async {
    await openHome(tester);
    await tester.ensureVisible(find.text('Play'));
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Level 1'), findsOneWidget);

    await tester.tap(find.text('Level 1'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Same level, same seed: this copy has the same board as the screen.
    final (from, to) = GameState(levels.first).findMove()!;
    for (final cell in [from, to]) {
      await tester.tap(find.byKey(ValueKey('cell-$cell')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 30));
    expect(find.textContaining('Moves 7'), findsOneWidget);
  });
}
