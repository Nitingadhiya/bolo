import 'dart:math';

import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';

class LetterPair {
  const LetterPair(this.letter, this.sticker);

  final String letter;
  final StickerDef sticker;
}

class LetterBoard {
  const LetterBoard(this.pairs, this.pictureOrder);

  /// Letters top to bottom on the left.
  final List<LetterPair> pairs;

  /// Indexes into [pairs], top to bottom on the right.
  final List<int> pictureOrder;
}

/// Two boards per round. Level 1: 2 pairs a board; level 2: 3; level 3: 4.
/// Every letter on a board is different, so each has exactly one picture.
abstract final class LetterMatchLogic {
  static int pairsFor(int level) => level.clamp(1, 3) + 1;

  static List<LetterBoard> boards(int level, AppLanguage lang, Random random, {int count = 2}) {
    final n = pairsFor(level);
    return [
      for (var b = 0; b < count; b++)
        () {
          final pairs = <LetterPair>[];
          for (final s in [...stickers]..shuffle(random)) {
            final letter = firstLetter(s.name.of(lang), lang);
            if (pairs.any((p) => p.letter == letter)) continue;
            pairs.add(LetterPair(letter, s));
            if (pairs.length == n) break;
          }
          var order = List.generate(pairs.length, (i) => i)..shuffle(random);
          if (order.length > 1 && List.generate(order.length, (i) => order[i] == i).every((x) => x)) {
            order = [...order.skip(1), order.first];
          }
          return LetterBoard(pairs, order);
        }(),
    ];
  }
}
