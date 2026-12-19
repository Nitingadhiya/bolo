import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/core/storage/key_value_store.dart';
import 'package:bolo/features/daily/daily_cubit.dart';
import 'package:bolo/features/daily/play_timer.dart';
import 'package:bolo/features/progress/progress_cubit.dart';
import 'package:bolo/games/memory_match/memory_match_logic.dart';
import 'package:bolo/games/word_hunt/word_hunt_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Word Hunt logic', () {
    test('cards and word pool follow the level table, target among the cards', () {
      for (final (level, n, pool) in [(1, 2, 8), (2, 3, 16), (3, 4, 24)]) {
        for (var seed = 0; seed < 30; seed++) {
          final allowed = stickers.take(pool).map((s) => s.id).toSet();
          final tasks = WordHuntLogic.tasks(level, Random(seed));
          expect(tasks, hasLength(5));
          for (var i = 0; i < tasks.length; i++) {
            final t = tasks[i];
            expect(t.cards, hasLength(n));
            expect(t.cards.map((c) => c.id).toSet(), hasLength(n));
            expect(t.cards.every((c) => allowed.contains(c.id)), isTrue);
            expect(t.cards, contains(t.target));
            if (i > 0) expect(t.target.id, isNot(tasks[i - 1].target.id));
          }
        }
      }
    });
  });

  group('Memory Match logic', () {
    test('the deck holds each picture exactly twice', () {
      for (final (level, pairs) in [(1, 3), (2, 4), (3, 6)]) {
        final deck = MemoryMatchLogic.deck(level, Random(level));
        expect(deck, hasLength(pairs * 2));
        final counts = <String, int>{};
        for (final c in deck) {
          counts[c.id] = (counts[c.id] ?? 0) + 1;
        }
        expect(counts.values.every((v) => v == 2), isTrue);
        expect(counts, hasLength(pairs));
      }
    });

    test('only misses beyond one per pair count as mistakes', () {
      expect(MemoryMatchLogic.mistakes(2, 3), 0);
      expect(MemoryMatchLogic.mistakes(3, 3), 0);
      expect(MemoryMatchLogic.mistakes(9, 3), 6);
    });
  });

  test('the word of the day is stable for a date and changes the next day', () {
    final a = wordOfTheDay(DateTime(2026, 12, 19, 8));
    expect(wordOfTheDay(DateTime(2026, 12, 19, 22)), same(a));
    expect(wordOfTheDay(DateTime(2026, 12, 20)), isNot(same(a)));
    expect(stickers, contains(wordOfTheDay(DateTime(2020, 1, 1))));
  });

  group('DailyCubit', () {
    test('visits fill the week strip with no penalty for gaps', () async {
      var now = DateTime(2026, 12, 14); // a Monday
      final store = MemoryStore();
      final daily = DailyCubit(store, clock: () => now);
      await daily.checkIn();
      await daily.checkIn();
      now = DateTime(2026, 12, 17); // Thursday, skipping two days
      await daily.checkIn();
      expect(daily.state.week(now), [true, false, false, true, false, false, false]);
      expect(daily.state.daysThisWeek(now), 2);
      expect(DailyCubit(store, clock: () => now).state.visits, hasLength(2));
    });

    test('the gift opens once a day', () async {
      var now = DateTime(2026, 12, 19, 9);
      final daily = DailyCubit(MemoryStore(), clock: () => now);
      expect(daily.state.giftWaiting(now), isTrue);
      expect(await daily.openGift(), isTrue);
      expect(await daily.openGift(), isFalse);
      now = DateTime(2026, 12, 20, 7);
      expect(daily.state.giftWaiting(now), isTrue);
    });

    test('the chosen hat is remembered', () async {
      final store = MemoryStore();
      await DailyCubit(store).wearHat(2);
      expect(DailyCubit(store).state.hat, 2);
    });
  });

  group('Mithu tree and hats', () {
    test('every 5th round unlocks the next hat', () async {
      final cubit = ProgressCubit(MemoryStore(), random: Random(1));
      for (var i = 1; i <= 10; i++) {
        final r = await cubit.finishRound(gameId: 'g', mistakes: 2, seconds: 1, words: const []);
        expect(r.newHat, i == 5 ? 0 : (i == 10 ? 1 : null), reason: 'round $i');
      }
      expect(cubit.state.totalRounds, 10);
      expect(cubit.state.hatsUnlocked, 2);
      expect(cubit.state.roundsToNextHat, 5);
    });

    test('the daily bonus sticker is a new one until the book is full', () async {
      final cubit = ProgressCubit(MemoryStore(), random: Random(4));
      final a = await cubit.awardBonusSticker();
      final b = await cubit.awardBonusSticker();
      expect(a, isNot(b));
      expect(cubit.state.earned, [a, b]);
      expect(cubit.state.totalRounds, 0, reason: 'a gift is not a round');
    });
  });

  group('PlayTimer', () {
    test('counts only foreground time and resets after a long break', () {
      var now = DateTime(2026, 12, 19, 10);
      final timer = PlayTimer(clock: () => now);
      now = now.add(const Duration(minutes: 9));
      expect(timer.overLimit(10), isFalse);
      timer.pause();
      now = now.add(const Duration(minutes: 20)); // in the background
      timer.resume();
      expect(timer.played, const Duration(minutes: 9));
      now = now.add(const Duration(minutes: 2));
      expect(timer.overLimit(10), isTrue);
      expect(timer.overLimit(0), isFalse, reason: '0 means no limit');
      timer.pause();
      now = now.add(const Duration(minutes: 45));
      timer.resume();
      expect(timer.played, Duration.zero);
    });
  });
}
