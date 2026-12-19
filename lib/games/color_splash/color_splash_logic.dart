import 'dart:math';

import '../../core/l10n/content.dart';

class ColorTask {
  const ColorTask(this.balloons, this.target);

  final List<GameColor> balloons;
  final GameColor target;
}

/// Level 1: 2 balloons from 4 colours; level 2: 3 from 6; level 3: 4 from 8.
abstract final class ColorSplashLogic {
  static (int balloons, int palette) spec(int level) => switch (level) {
    1 => (2, 4),
    2 => (3, 6),
    _ => (4, 8),
  };

  /// Five tasks; the target colour never repeats twice in a row.
  static List<ColorTask> tasks(int level, Random random, {int count = 5}) {
    final (n, paletteSize) = spec(level);
    final palette = gameColors.take(paletteSize).toList();
    final out = <ColorTask>[];
    String? last;
    for (var i = 0; i < count; i++) {
      final balloons = ([...palette]..shuffle(random)).take(n).toList();
      final options = balloons.where((b) => b.id != last).toList();
      final target = options[random.nextInt(options.length)];
      last = target.id;
      out.add(ColorTask(balloons, target));
    }
    return out;
  }
}
