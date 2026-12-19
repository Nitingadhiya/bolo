import 'dart:math';

import '../../core/l10n/content.dart';

class CountTask {
  const CountTask(this.count, this.fruit, this.options);

  final int count;
  final FruitKind fruit;

  /// Three number buttons, sorted, one of them [count].
  final List<int> options;
}

/// Level 1: 1-3 fruits; level 2: 1-5; level 3: 1-10.
abstract final class CountFruitsLogic {
  static int maxFor(int level) => switch (level) {
    1 => 3,
    2 => 5,
    _ => 10,
  };

  static List<CountTask> tasks(int level, Random random, {int count = 5}) {
    final max = maxFor(level);
    final pool = <int>[];
    while (pool.length < count) {
      pool.addAll(List.generate(max, (i) => i + 1)..shuffle(random));
    }
    return [
      for (var i = 0; i < count; i++)
        CountTask(pool[i], FruitKind.values[random.nextInt(FruitKind.values.length)], options(pool[i], random)),
    ];
  }

  /// The answer and two near neighbours, all between 1 and 10.
  static List<int> options(int answer, Random random) {
    final near = [answer - 2, answer - 1, answer + 1, answer + 2].where((v) => v >= 1 && v <= 10).toList()..shuffle(random);
    near.sort((a, b) => (a - answer).abs().compareTo((b - answer).abs()));
    return [answer, ...near.take(2)]..sort();
  }
}
