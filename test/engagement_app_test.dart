import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/features/progress/progress_cubit.dart';
import 'package:bolo/features/stickers/reward_screen.dart';
import 'package:bolo/games/memory_match/memory_match_logic.dart';
import 'package:bolo/games/memory_match/memory_match_screen.dart';
import 'package:bolo/games/word_hunt/word_hunt_logic.dart';
import 'package:bolo/games/word_hunt/word_hunt_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('the daily gift opens once with a bonus sticker and the word of the day', (tester) async {
    final h = Harness(giftOpened: false);
    await h.pump(tester);
    await tester.pump();
    expect(find.byKey(const ValueKey('gift-box')), findsOneWidget);
    expect(h.voice.said.last, giftForYou.gu.text);

    await tester.tap(find.byKey(const ValueKey('gift-box')));
    await wait(tester, 500);
    expect(h.progress.state.earned, hasLength(1));
    expect(h.voice.said.last, contains(wordOfTheDay(h.clock()).name.gu.text));

    await tester.tap(find.byKey(const ValueKey('gift-close')));
    await wait(tester, 300);
    expect(find.byKey(const ValueKey('gift-box')), findsNothing);
    expect(find.byKey(const ValueKey('gift-button')), findsNothing, reason: 'no second gift today');
    expect(find.text('1 / 24'), findsOneWidget);
  });

  testWidgets('after the play limit, Mithu suggests a break; a grown-up can hold to continue', (tester) async {
    var now = DateTime(2026, 12, 19, 10);
    final h = Harness(clock: () => now);
    await h.pump(tester);
    now = now.add(const Duration(minutes: 21)); // default limit is 20 minutes
    await tester.tap(find.byKey(const ValueKey('tile-word_hunt')));
    await wait(tester, 600);
    expect(find.text(mithuSleepy.gu.text), findsOneWidget);

    final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('break-hold'))));
    await wait(tester, 3300);
    await hold.up();
    await wait(tester, 600);
    expect(find.text(mithuSleepy.gu.text), findsNothing);
    expect(h.timer.overLimit(20), isFalse);
  });

  testWidgets('Word Hunt: a full round, naming each wrong pick', (tester) async {
    final h = Harness();
    final tasks = WordHuntLogic.tasks(1, Random(3));
    await h.pump(tester, home: WordHuntScreen(random: Random(3)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    expect(h.voice.said.last, '${tasks.first.target.name.gu.text} ${whereIs.gu.text}');
    for (var i = 0; i < 5; i++) {
      final t = tasks[i];
      if (i == 0) {
        final wrong = t.cards.firstWhere((c) => c.id != t.target.id);
        await tester.tap(find.byKey(ValueKey('card-${wrong.id}')));
        await wait(tester, 300);
        expect(h.voice.said.last, startsWith(wrong.name.gu.text));
      }
      await tester.tap(find.byKey(ValueKey('card-${t.target.id}')));
      await wait(tester, 1600);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
  });

  testWidgets('Memory Match: find every pair', (tester) async {
    final h = Harness();
    final deck = MemoryMatchLogic.deck(1, Random(8));
    await h.pump(tester, home: MemoryMatchScreen(random: Random(8)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    // One miss first.
    final miss = deck.indexWhere((c) => c.id != deck[0].id);
    await tester.tap(find.byKey(const ValueKey('mm-0')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(ValueKey('mm-$miss')));
    await wait(tester, 1400);
    final done = <int>{};
    for (var i = 0; i < deck.length; i++) {
      if (done.contains(i)) continue;
      final j = deck.indexWhere((c) => c.id == deck[i].id, i + 1);
      await tester.tap(find.byKey(ValueKey('mm-$i')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(ValueKey('mm-$j')));
      await wait(tester, 1500);
      done.addAll([i, j]);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
    expect(h.voice.said, contains(deck[0].name.gu.text));
  });

  testWidgets('the 5th round shows a new hat that Mithu can wear', (tester) async {
    final h = Harness();
    RoundResult? result;
    for (var i = 0; i < 5; i++) {
      result = await h.progress.finishRound(gameId: 'g', mistakes: 2, seconds: 1, words: const []);
    }
    expect(result!.newHat, 0);
    await h.pump(tester, home: RewardScreen(result: result));
    await wait(tester, 800);
    expect(find.text(newHat.gu.text), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wear-hat')));
    await wait(tester, 200);
    expect(h.daily.state.hat, 0);
  });
}
