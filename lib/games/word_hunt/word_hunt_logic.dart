import 'dart:math';

import '../../core/l10n/content.dart';

class WordTask {
  const WordTask(this.cards, this.target);

  final List<StickerDef> cards;
  final StickerDef target;
}

/// Level 1: 2 pictures from the first 8 words; level 2: 3 from 16;
/// level 3: 4 from all 24.
abstract final class WordHuntLogic {
  static (int cards, int pool) spec(int level) => switch (level) {
    1 => (2, 8),
    2 => (3, 16),
    _ => (4, 24),
  };

  static List<WordTask> tasks(int level, Random random, {int count = 5}) {
    final (n, poolSize) = spec(level);
    final pool = stickers.take(poolSize).toList();
    final out = <WordTask>[];
    String? last;
    for (var i = 0; i < count; i++) {
      final cards = ([...pool]..shuffle(random)).take(n).toList();
      final options = cards.where((c) => c.id != last).toList();
      final target = options[random.nextInt(options.length)];
      last = target.id;
      out.add(WordTask(cards, target));
    }
    return out;
  }
}
