import 'dart:math';

import 'package:bolo/core/l10n/content.dart';
import 'package:bolo/games/color_splash/color_splash_logic.dart';
import 'package:bolo/games/count_fruits/count_fruits_logic.dart';
import 'package:bolo/games/shape_sorter/shape_sorter_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Color Splash', () {
    test('balloon and palette sizes follow the level table', () {
      for (final (level, n, palette) in [(1, 2, 4), (2, 3, 6), (3, 4, 8)]) {
        for (var seed = 0; seed < 30; seed++) {
          final tasks = ColorSplashLogic.tasks(level, Random(seed));
          expect(tasks, hasLength(5));
          final allowed = gameColors.take(palette).map((c) => c.id).toSet();
          for (final t in tasks) {
            expect(t.balloons, hasLength(n));
            expect(t.balloons.map((b) => b.id).toSet(), hasLength(n), reason: 'no duplicate colours');
            expect(t.balloons.every((b) => allowed.contains(b.id)), isTrue);
            expect(t.balloons, contains(t.target));
          }
        }
      }
    });

    test('the target colour never repeats twice in a row', () {
      for (var seed = 0; seed < 100; seed++) {
        final tasks = ColorSplashLogic.tasks(1, Random(seed));
        for (var i = 1; i < tasks.length; i++) {
          expect(tasks[i].target.id, isNot(tasks[i - 1].target.id));
        }
      }
    });
  });

  group('Shape Sorter', () {
    test('every level places exactly 5 shapes across boards', () {
      for (final level in [1, 2, 3]) {
        for (var seed = 0; seed < 30; seed++) {
          final boards = ShapeSorterLogic.boards(level, Random(seed));
          expect(boards.fold<int>(0, (s, b) => s + b.shapes.length), 5);
          for (final b in boards) {
            expect(b.homes.toSet(), b.shapes.toSet(), reason: 'each shape has its home');
            expect(b.shapes.toSet(), hasLength(b.shapes.length));
          }
        }
      }
    });

    test('levels add triangle then star', () {
      expect(ShapeSorterLogic.kindsFor(1), [ShapeKind.circle, ShapeKind.square]);
      expect(ShapeSorterLogic.kindsFor(2), contains(ShapeKind.triangle));
      expect(ShapeSorterLogic.kindsFor(3), contains(ShapeKind.star));
    });

    test('homes are not in the same order as the shapes', () {
      for (var seed = 0; seed < 50; seed++) {
        for (final b in ShapeSorterLogic.boards(2, Random(seed))) {
          if (b.shapes.length > 1) expect(b.homes, isNot(orderedEquals(b.shapes)));
        }
      }
    });
  });

  group('Count the Fruits', () {
    test('counts stay inside the level range', () {
      for (final (level, max) in [(1, 3), (2, 5), (3, 10)]) {
        for (var seed = 0; seed < 30; seed++) {
          for (final t in CountFruitsLogic.tasks(level, Random(seed))) {
            expect(t.count, inInclusiveRange(1, max));
          }
        }
      }
    });

    test('options are 3 different sorted numbers including the answer', () {
      for (var answer = 1; answer <= 10; answer++) {
        for (var seed = 0; seed < 20; seed++) {
          final o = CountFruitsLogic.options(answer, Random(seed));
          expect(o, hasLength(3));
          expect(o.toSet(), hasLength(3));
          expect(o, contains(answer));
          expect(o, orderedEquals([...o]..sort()));
          expect(o.every((v) => v >= 1 && v <= 10), isTrue);
        }
      }
    });
  });

  test('every word has Gujarati, Hindi and English text and a Latin spelling', () {
    final phrases = [
      for (final c in gameColors) c.name,
      ...shapeNames.values,
      ...numberNames,
      ...fruitNames.values,
      ...howManyFruit.values,
      for (final s in stickers) s.name,
      ...praises,
      tryAgain,
      roundDone,
      mithuHello,
    ];
    for (final p in phrases) {
      for (final say in [p.gu, p.hi, p.en]) {
        expect(say.text.trim(), isNotEmpty);
        expect(say.latin.trim(), isNotEmpty);
        expect(RegExp(r'^[\x00-\x7F]+$').hasMatch(say.latin), isTrue, reason: '"${say.latin}" must be Latin letters');
      }
    }
    expect(stickers, hasLength(24));
  });
}
