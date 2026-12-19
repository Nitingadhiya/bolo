import 'dart:math';

import '../../core/l10n/content.dart';

class OddItem {
  const OddItem(this.sticker, this.argb);

  final StickerDef sticker;

  /// Colour the picture is drawn in.
  final int argb;
}

class OddTask {
  const OddTask(this.items, this.odd);

  final List<OddItem> items;

  /// Index of the different one.
  final int odd;
}

/// Level 1: 3 pictures, a different picture; level 2: 4 pictures;
/// level 3: 4 pictures where the odd one is the same picture in another colour.
abstract final class OddOneOutLogic {
  static int sizeFor(int level) => level <= 1 ? 3 : 4;

  static List<OddTask> tasks(int level, Random random, {int count = 5}) => [for (var i = 0; i < count; i++) _task(level, random)];

  static OddTask _task(int level, Random random) {
    final n = sizeFor(level);
    final picks = ([...stickers]..shuffle(random)).take(2).toList();
    final same = picks[0];
    final OddItem oddItem;
    if (level >= 3) {
      final colours = gameColors.where((c) => c.argb != same.argb).toList();
      oddItem = OddItem(same, colours[random.nextInt(colours.length)].argb);
    } else {
      oddItem = OddItem(picks[1], picks[1].argb);
    }
    final odd = random.nextInt(n);
    return OddTask([for (var i = 0; i < n; i++) i == odd ? oddItem : OddItem(same, same.argb)], odd);
  }
}
