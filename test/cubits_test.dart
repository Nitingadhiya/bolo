import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/core/l10n/language.dart';
import 'package:bolo/core/storage/key_value_store.dart';
import 'package:bolo/features/progress/progress_cubit.dart';
import 'package:bolo/features/settings/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('levels (FR-10)', () {
    test('0 or 1 mistakes moves up, 5 or more moves down, otherwise stays', () {
      expect(ProgressCubit.nextLevel(1, 0), 2);
      expect(ProgressCubit.nextLevel(2, 1), 3);
      expect(ProgressCubit.nextLevel(3, 0), 3);
      expect(ProgressCubit.nextLevel(2, 2), 2);
      expect(ProgressCubit.nextLevel(2, 4), 2);
      expect(ProgressCubit.nextLevel(2, 5), 1);
      expect(ProgressCubit.nextLevel(1, 9), 1);
    });
  });

  group('ProgressCubit', () {
    test('games start at level 1 and a clean round moves up', () async {
      final cubit = ProgressCubit(MemoryStore(), random: Random(1));
      expect(cubit.state.levelOf('color_splash'), 1);
      final r = await cubit.finishRound(gameId: 'color_splash', mistakes: 0, seconds: 40, words: ['color.red']);
      expect(r.oldLevel, 1);
      expect(r.newLevel, 2);
      expect(cubit.state.levelOf('color_splash'), 2);
    });

    test('stickers are unique until all 24 are earned, then repeat (FR-11, FR-13)', () async {
      final cubit = ProgressCubit(MemoryStore(), random: Random(3));
      final seen = <int>{};
      for (var i = 0; i < stickers.length; i++) {
        final r = await cubit.finishRound(gameId: 'g', mistakes: 2, seconds: 10, words: const []);
        expect(r.isRepeat, isFalse);
        expect(seen.add(r.stickerIndex), isTrue);
      }
      final extra = await cubit.finishRound(gameId: 'g', mistakes: 2, seconds: 10, words: const []);
      expect(extra.isRepeat, isTrue);
      expect(cubit.state.earnedSet, hasLength(24));
      expect(cubit.state.newest, extra.stickerIndex);
    });

    test('progress survives a restart and reset clears it (FR-16)', () async {
      final store = MemoryStore();
      final a = ProgressCubit(store, random: Random(2));
      await a.finishRound(gameId: 'count_fruits', mistakes: 0, seconds: 30, words: ['num.3']);
      final b = ProgressCubit(store);
      expect(b.state.levelOf('count_fruits'), 2);
      expect(b.state.earned, hasLength(1));
      expect(b.state.history.single.words, ['num.3']);
      await b.reset();
      expect(ProgressCubit(store).state.earned, isEmpty);
    });

    test('the weekly report only counts the last 7 days', () async {
      var now = DateTime(2026, 12, 1);
      final cubit = ProgressCubit(MemoryStore(), random: Random(1), clock: () => now);
      await cubit.finishRound(gameId: 'g', mistakes: 0, seconds: 60, words: const []);
      now = DateTime(2026, 12, 10);
      await cubit.finishRound(gameId: 'g', mistakes: 0, seconds: 60, words: const []);
      expect(cubit.state.lastWeek(now), hasLength(1));
    });
  });

  group('SettingsCubit', () {
    test('defaults to Gujarati with sound on, and remembers changes', () async {
      final store = MemoryStore();
      final cubit = SettingsCubit(store);
      expect(cubit.state.language, AppLanguage.gujarati);
      expect(cubit.state.soundOn, isTrue);
      await cubit.setLanguage(AppLanguage.hindi);
      await cubit.setSound(false);
      final again = SettingsCubit(store);
      expect(again.state.language, AppLanguage.hindi);
      expect(again.state.soundOn, isFalse);
    });
  });

  test('Family Pass answers are counted', () async {
    final survey = SurveyStore(MemoryStore());
    await survey.add('Yes');
    await survey.add('Yes');
    await survey.add('No');
    expect(survey.counts, {'Yes': 2, 'Maybe': 0, 'No': 1});
  });
}
