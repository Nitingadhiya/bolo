import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/core/l10n/language.dart';
import 'package:bolo/games/letter_match/letter_match_logic.dart';
import 'package:bolo/games/letter_match/letter_match_screen.dart';
import 'package:bolo/games/odd_one_out/odd_one_out_logic.dart';
import 'package:bolo/games/odd_one_out/odd_one_out_screen.dart';
import 'package:bolo/games/sort_baskets/sort_baskets_logic.dart';
import 'package:bolo/games/sort_baskets/sort_baskets_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Letter Match logic', () {
    test('each board has distinct first letters that match their pictures', () {
      for (final lang in AppLanguage.values) {
        for (final level in [1, 2, 3]) {
          for (var seed = 0; seed < 20; seed++) {
            final boards = LetterMatchLogic.boards(level, lang, Random(seed));
            expect(boards, hasLength(2));
            for (final b in boards) {
              expect(b.pairs, hasLength(level + 1));
              expect(b.pairs.map((p) => p.letter).toSet(), hasLength(b.pairs.length));
              for (final p in b.pairs) {
                expect(p.letter, firstLetter(p.sticker.name.of(lang), lang));
              }
              expect(b.pictureOrder.toSet(), Set.of(List.generate(b.pairs.length, (i) => i)));
            }
          }
        }
      }
    });

    test('first letters drop vowel signs', () {
      expect(firstLetter(const Say('કેરી', 'keri'), AppLanguage.gujarati), 'ક');
      expect(firstLetter(const Say('सूरज', 'suraj'), AppLanguage.hindi), 'स');
      expect(firstLetter(const Say('sun', 'sun'), AppLanguage.english), 'S');
    });
  });

  group('Odd One Out logic', () {
    test('exactly one item differs', () {
      for (final level in [1, 2, 3]) {
        for (var seed = 0; seed < 40; seed++) {
          for (final t in OddOneOutLogic.tasks(level, Random(seed))) {
            expect(t.items, hasLength(OddOneOutLogic.sizeFor(level)));
            final key = t.items.map((i) => '${i.sticker.id}/${i.argb}').toList();
            final oddKey = key[t.odd];
            expect(key.where((k) => k == oddKey), hasLength(1));
            expect(key.where((k) => k != oddKey).toSet(), hasLength(1));
            if (level >= 3) expect(t.items[t.odd].sticker, same(t.items[(t.odd + 1) % t.items.length].sticker));
          }
        }
      }
    });
  });

  group('Sort the Baskets logic', () {
    test('every toy has a basket and every basket gets a toy', () {
      for (final (level, b, n) in [(1, 2, 4), (2, 2, 6), (3, 3, 6)]) {
        for (var seed = 0; seed < 30; seed++) {
          final board = SortBasketsLogic.board(level, Random(seed));
          expect(board.baskets, hasLength(b));
          expect(board.toys, hasLength(n));
          final ids = board.baskets.map((c) => c.id).toSet();
          expect(ids, hasLength(b));
          expect(board.toys.every((t) => ids.contains(t.colour.id)), isTrue);
          expect(board.toys.map((t) => t.colour.id).toSet(), ids);
        }
      }
    });
  });

  testWidgets('Letter Match: draw lines from letters to pictures', (tester) async {
    final h = Harness();
    final boards = LetterMatchLogic.boards(1, AppLanguage.gujarati, Random(6));
    await h.pump(tester, home: LetterMatchScreen(random: Random(6)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    var first = true;
    for (final board in boards) {
      for (var i = 0; i < board.pairs.length; i++) {
        final row = board.pictureOrder.indexOf(i);
        if (first) {
          // A wrong line first.
          final wrongRow = (row + 1) % board.pairs.length;
          await tester.dragFrom(
            tester.getCenter(find.byKey(ValueKey('letter-$i'))),
            tester.getCenter(find.byKey(ValueKey('picture-$wrongRow'))) - tester.getCenter(find.byKey(ValueKey('letter-$i'))),
          );
          await wait(tester, 300);
          expect(h.sound.played, contains('boop'));
          first = false;
        }
        final from = tester.getCenter(find.byKey(ValueKey('letter-$i')));
        final to = tester.getCenter(find.byKey(ValueKey('picture-$row')));
        await tester.dragFrom(from, to - from);
        await wait(tester, 1500);
        expect(h.voice.said.any((s) => s.startsWith(board.pairs[i].letter)), isTrue);
      }
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
  });

  testWidgets('Letter Match: tap a letter, then its picture', (tester) async {
    final h = Harness();
    final board = LetterMatchLogic.boards(1, AppLanguage.gujarati, Random(2)).first;
    await h.pump(tester, home: LetterMatchScreen(random: Random(2)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('letter-0')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('picture-${board.pictureOrder.indexOf(0)}')));
    await wait(tester, 300);
    expect(h.sound.played, contains('chime'));
    await wait(tester, 1500);
  });

  testWidgets('Odd One Out: a full round', (tester) async {
    final h = Harness();
    final tasks = OddOneOutLogic.tasks(1, Random(4));
    await h.pump(tester, home: OddOneOutScreen(random: Random(4)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    expect(h.voice.said.last, whichIsDifferent.gu.text);
    for (var i = 0; i < 5; i++) {
      if (i == 0) {
        await tester.tap(find.byKey(ValueKey('odd-${(tasks[i].odd + 1) % tasks[i].items.length}')));
        await wait(tester, 300);
        expect(h.sound.played, contains('boop'));
      }
      await tester.tap(find.byKey(ValueKey('odd-${tasks[i].odd}')));
      await wait(tester, 1500);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
  });

  testWidgets('Sort the Baskets: drag and tap every toy into its basket', (tester) async {
    final h = Harness();
    final board = SortBasketsLogic.board(1, Random(5));
    await h.pump(tester, home: SortBasketsScreen(random: Random(5)));
    await tester.tap(find.bySemanticsLabel('Start the game'));
    await tester.pump();
    for (var i = 0; i < board.toys.length; i++) {
      final basket = find.byKey(ValueKey('basket-${board.toys[i].colour.id}'));
      if (i.isEven) {
        final from = tester.getCenter(find.byKey(ValueKey('toy-$i')));
        final g = await tester.startGesture(from);
        await tester.pump(const Duration(milliseconds: 50));
        await g.moveTo(Offset.lerp(from, tester.getCenter(basket), .5)!);
        await tester.pump();
        await g.moveTo(tester.getCenter(basket));
        await tester.pump();
        await g.up();
      } else {
        await tester.tap(find.byKey(ValueKey('toy-$i')));
        await tester.pump();
        await tester.tap(basket);
      }
      await wait(tester, 1000);
    }
    expect(find.text(getSticker.gu.text), findsOneWidget);
    expect(h.voice.said, contains(startsWith(board.toys.first.colour.name.gu.text)));
  });
}
