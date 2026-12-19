import 'package:flutter/material.dart';

import '../painters/mithu_painter.dart';

/// Mithu, who hops when happy.
class Mithu extends StatelessWidget {
  const Mithu({super.key, this.mood = MithuMood.idle, this.size = 72});

  final MithuMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final body = CustomPaint(size: Size.square(size), painter: MithuPainter(mood));
    final label = switch (mood) {
      MithuMood.happy => 'Mithu cheers',
      MithuMood.oops => 'Mithu says try again',
      MithuMood.sleepy => 'Mithu is sleepy',
      MithuMood.idle => 'Mithu the parrot',
    };
    if (reduce || mood != MithuMood.happy) return Semantics(label: label, child: body);
    return Semantics(
      label: label,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(mood),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        builder: (context, t, child) {
          final lift = t < .35 ? t / .35 : 1 - (t - .35) / .65;
          return Transform.translate(offset: Offset(0, -16 * lift), child: child);
        },
        child: body,
      ),
    );
  }
}
