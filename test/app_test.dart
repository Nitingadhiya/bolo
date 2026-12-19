import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/core/storage/key_value_store.dart';
import 'package:bolo/features/parent/parent_gate_screen.dart';
import 'package:bolo/games/color_splash/color_splash_logic.dart';
import 'package:bolo/games/color_splash/color_splash_screen.dart';
import 'package:bolo/games/count_fruits/count_fruits_logic.dart';
import 'package:bolo/games/count_fruits/count_fruits_screen.dart';
import 'package:bolo/games/shape_sorter/shape_sorter_logic.dart';
import 'package:bolo/games/shape_sorter/shape_sorter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('home shows the 8 games, the Family Pass tile and stickers (FR-2)', (tester) async {
    final h = Harness();
    await h.pump(tester);
    expect(find.text('Bolo'), findsOneWidget);
    expect(find.text('Color Splash'), findsOneWidget);
    expect(find.text('Shape Sorter'), findsOneWidget);
    expect(find.text('Count the Fruits'), findsOneWidget);
    expect(find.text('Word Hunt'), findsOneWidget);
    // Gujarati by default.
    expect(find.text('રંગ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('4 more games'), 200);
    expect(find.text('Letter Match'), findsOneWidget);
    expect(find.text('Sort the Baskets'), findsOneWidget);
    expect(find.text('4 more games'), findsOneWidget);
    expect(find.text('0 / 24'), findsOneWidget);
  });

  testWidgets('tapping a tile speaks its skill and opens the game (FR-3)', (tester) async {
    final h = Harness();
    await h.pump(tester);
    await tester.tap(find.byKey(const ValueKey('tile-color_splash')));
    await wait(tester, 600);
    expect(h.voice.said.first, 'રંગ');
    expect(find.text('રમવા દબાવો'), findsOneWidget); // start button label
  });

  testWidgets('Color Splash: a full round with one mistake ends in a sticker', (tester) async {
    final h = Harness();
    final tasks = ColorSplashLogic.tasks(1, Random(11));
    await h.pump(tester, home: ColorSplashScreen(random: Random(11)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    expect(h.voice.said.last, contains(tasks.first.target.name.gu.text));

    for (var i = 0; i < 5; i++) {
      final t = tasks[i];
      if (i == 0) {
        final wrong = t.balloons.indexWhere((b) => b.id != t.target.id);
        await tester.tap(find.byKey(ValueKey('slot$wrong-${t.balloons[wrong].id}')));
        await wait(tester, 300);
        expect(h.sound.played, contains('boop'));
        expect(h.voice.said.last, startsWith(tryAgain.gu.text));
      }
      final right = t.balloons.indexWhere((b) => b.id == t.target.id);
      await tester.tap(find.byKey(ValueKey('slot$right-${t.target.id}')));
      await wait(tester, 1500);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
    expect(h.sound.played, contains('fanfare'));

    await tester.tap(find.bySemanticsLabel('Get my sticker'));
    await wait(tester, 800);
    expect(h.progress.state.earned, hasLength(1));
    // 1 mistake: still moves up a level (FR-10).
    expect(h.progress.state.levelOf(colorSplashId), 2);
    expect(find.text(playMore.gu.text), findsOneWidget);
  });

  testWidgets('Count the Fruits: counting aloud, then the right number', (tester) async {
    final h = Harness();
    final tasks = CountFruitsLogic.tasks(1, Random(5));
    await h.pump(tester, home: CountFruitsScreen(random: Random(5)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      final t = tasks[i];
      for (var f = 0; f < t.count; f++) {
        await tester.tap(find.bySemanticsLabel(RegExp('^${fruitNames[t.fruit]!.en.text} ${f + 1}')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(h.voice.said.last, numberNames[f + 1].gu.text);
      }
      await tester.tap(find.byKey(ValueKey('option${t.count}')));
      await wait(tester, 1800);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
    expect(h.sound.played.where((s) => s.startsWith('count_')), isNotEmpty);
  });

  testWidgets('Shape Sorter: tap a shape, then its home, for 5 shapes', (tester) async {
    final h = Harness();
    final boards = ShapeSorterLogic.boards(1, Random(9));
    await h.pump(tester, home: ShapeSorterScreen(random: Random(9)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    var placed = 0;
    for (final board in boards) {
      for (final kind in board.shapes) {
        if (placed == 0) {
          final wrongHome = board.homes.firstWhere((k) => k != kind);
          await tester.tap(find.bySemanticsLabel('${shapeNames[kind]!.en.text} shape'));
          await tester.pump();
          await tester.tap(find.bySemanticsLabel('${shapeNames[wrongHome]!.en.text} home'));
          await wait(tester, 300);
          expect(h.sound.played, contains('boop'));
        }
        await tester.tap(find.bySemanticsLabel('${shapeNames[kind]!.en.text} shape'));
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('${shapeNames[kind]!.en.text} home'));
        await wait(tester, 1300);
        placed++;
      }
    }
    expect(placed, 5);
    expect(find.text(getSticker.gu.text), findsOneWidget);
  });

  testWidgets('Shape Sorter: dragging a shape onto its home places it', (tester) async {
    final h = Harness();
    final board = ShapeSorterLogic.boards(1, Random(4)).first;
    await h.pump(tester, home: ShapeSorterScreen(random: Random(4)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    final kind = board.shapes.first;
    final from = tester.getCenter(find.bySemanticsLabel('${shapeNames[kind]!.en.text} shape'));
    final to = tester.getCenter(find.bySemanticsLabel('${shapeNames[kind]!.en.text} home'));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(Offset.lerp(from, to, .5)!);
    await tester.pump();
    await gesture.moveTo(to);
    await tester.pump();
    await gesture.up();
    await wait(tester, 300);
    expect(h.sound.played, contains('chime'));
    await wait(tester, 1200);
  });

  testWidgets('parent gate opens only after a 3-second hold (FR-14)', (tester) async {
    final h = Harness();
    await h.pump(tester, home: const ParentGateScreen(next: GateTarget.parentArea));
    final lock = find.byKey(const ValueKey('gate-lock'));
    final early = await tester.startGesture(tester.getCenter(lock));
    await tester.pump(const Duration(seconds: 1));
    await early.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Parent settings'), findsNothing);

    final hold = await tester.startGesture(tester.getCenter(lock));
    await wait(tester, 2500);
    expect(find.text('Parent settings'), findsNothing);
    await wait(tester, 800);
    await hold.up();
    await tester.pumpAndSettle();
    expect(find.text('Parent settings'), findsOneWidget);
  });

  testWidgets('parent area: language switch, sound and the Family Pass question', (tester) async {
    final h = Harness(store: MemoryStore());
    await h.pump(
      tester,
      home: const ParentGateScreen(next: GateTarget.parentArea, holdTime: Duration(milliseconds: 10)),
    );
    final g = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('gate-lock'))));
    await wait(tester, 300);
    await g.up();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('lang-hi')));
    await tester.pumpAndSettle();
    expect(h.store.read('settings.language'), 'hi');

    await tester.scrollUntilVisible(find.byType(Switch), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(h.sound.enabled, isFalse);

    await tester.scrollUntilVisible(find.text('Bolo Family Pass'), -200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bolo Family Pass'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pass-cta')));
    await tester.pumpAndSettle();
    expect(find.text('Would you pay for this?'), findsOneWidget);
    await tester.ensureVisible(find.text('Maybe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maybe'));
    await tester.pumpAndSettle();
    expect(h.services.survey.counts['Maybe'], 1);
  });
}
