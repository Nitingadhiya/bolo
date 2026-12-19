import 'dart:math';

import '../../core/l10n/content.dart';

class ShapeBoard {
  const ShapeBoard(this.shapes, this.homes);

  /// Order of the shapes in the tray at the top.
  final List<ShapeKind> shapes;

  /// Order of the homes along the bottom.
  final List<ShapeKind> homes;
}

/// Level 1: circle and square; level 2: + triangle; level 3: + star.
/// A round places 5 shapes; when a board is full a new one slides in.
abstract final class ShapeSorterLogic {
  static List<ShapeKind> kindsFor(int level) => ShapeKind.values.take(level.clamp(1, 3) + 1).toList();

  static List<ShapeBoard> boards(int level, Random random, {int total = 5}) {
    final kinds = kindsFor(level);
    final out = <ShapeBoard>[];
    var remaining = total;
    while (remaining > 0) {
      final n = min(kinds.length, remaining);
      final shapes = ([...kinds]..shuffle(random)).take(n).toList();
      var homes = [...shapes]..shuffle(random);
      if (n > 1 && _same(homes, shapes)) homes = [...homes.skip(1), homes.first];
      out.add(ShapeBoard(shapes, homes));
      remaining -= n;
    }
    return out;
  }

  static bool _same(List<ShapeKind> a, List<ShapeKind> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
