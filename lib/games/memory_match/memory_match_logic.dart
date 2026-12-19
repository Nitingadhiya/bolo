import 'dart:math';

import '../../core/l10n/content.dart';

/// Level 1: 3 pairs; level 2: 4 pairs; level 3: 6 pairs.
abstract final class MemoryMatchLogic {
  static int pairsFor(int level) => switch (level) {
    1 => 3,
    2 => 4,
    _ => 6,
  };

  /// A shuffled deck holding each chosen picture twice.
  static List<StickerDef> deck(int level, Random random) {
    final picks = ([...stickers]..shuffle(random)).take(pairsFor(level)).toList();
    return [...picks, ...picks]..shuffle(random);
  }

  /// Turning cards over is how the game is played, so only misses beyond one
  /// per pair count as mistakes for levelling.
  static int mistakes(int misses, int pairs) => max(0, misses - pairs);
}
