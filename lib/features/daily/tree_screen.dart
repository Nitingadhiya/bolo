import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/content.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/squishy.dart';
import '../progress/progress_cubit.dart';
import 'daily_cubit.dart';

/// Mithu's tree: one mango for every round played, and a new hat for Mithu
/// every 5 rounds. A long-term goal that is always moving forward.
class TreeScreen extends StatelessWidget {
  const TreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressCubit>().state;
    final daily = context.watch<DailyCubit>().state;
    final lang = context.language;
    return Scaffold(
      backgroundColor: const Color(0xFFE6F6FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Squishy(
                    label: 'Back to home',
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.home_rounded, color: BoloColors.ink),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(mithuTree.of(lang).text, style: bolo(26, weight: FontWeight.w900)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, color: Color(0xFFFFB938), size: 14),
                        const SizedBox(width: 6),
                        Text('${progress.totalRounds}', style: bolo(18, weight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: CustomPaint(painter: TreePainter(progress.totalRounds))),
                    const Positioned(right: 8, bottom: 8, child: Mithu(size: 96)),
                  ],
                ),
              ),
              if (progress.roundsToNextHat > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < roundsPerHat; i++)
                        Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < roundsPerHat - progress.roundsToNextHat ? const Color(0xFFFFB938) : Colors.white,
                            border: Border.all(color: const Color(0xFFFFB938), width: 2),
                          ),
                        ),
                      const SizedBox(width: 8),
                      const Icon(Icons.redeem_rounded, color: BoloColors.purple),
                    ],
                  ),
                ),
              SizedBox(
                height: 104,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _HatChoice(index: -1, unlocked: true, worn: daily.hat == -1),
                    for (var i = 0; i < hats.length; i++) _HatChoice(index: i, unlocked: i < progress.hatsUnlocked, worn: daily.hat == i),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HatChoice extends StatelessWidget {
  const _HatChoice({required this.index, required this.unlocked, required this.worn});

  final int index;
  final bool unlocked;
  final bool worn;

  @override
  Widget build(BuildContext context) {
    final name = index < 0 ? 'No hat' : hats[index].name;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Squishy(
        label: unlocked ? (worn ? '$name, wearing' : 'Wear $name') : '$name, locked',
        onTap: unlocked ? () => context.read<DailyCubit>().wearHat(index) : null,
        child: Container(
          width: 88,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: worn ? BoloColors.ink : Colors.transparent, width: 3),
          ),
          child: unlocked
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Mithu(size: 56, hat: index),
                    Text(
                      name,
                      style: bolo(11, weight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
              : const Center(child: Icon(Icons.lock_rounded, color: Color(0xFFB7C0CF))),
        ),
      ),
    );
  }
}

/// A tree with up to 30 mangoes; more rounds than that fill it every time.
class TreePainter extends CustomPainter {
  const TreePainter(this.rounds);

  final int rounds;

  static List<Offset> slots() {
    final r = Random(42);
    final out = <Offset>[];
    while (out.length < 30) {
      final p = Offset(r.nextDouble() * 2 - 1, r.nextDouble() * 2 - 1);
      if (p.distance < .92 && out.every((o) => (o - p).distance > .26)) out.add(p);
    }
    return out;
  }

  static final _slots = slots();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final ground = size.height * .94;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, ground), width: size.width * .9, height: 40),
      Paint()..color = const Color(0xFF9EDB8A),
    );
    final trunk = Path()
      ..moveTo(cx - 18, ground)
      ..quadraticBezierTo(cx - 10, size.height * .6, cx - 14, size.height * .45)
      ..lineTo(cx + 14, size.height * .45)
      ..quadraticBezierTo(cx + 10, size.height * .6, cx + 18, ground)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFF8A5A3B));
    final crownC = Offset(cx, size.height * .36);
    final rad = min(size.width * .44, size.height * .33);
    final leaf = Paint()..color = const Color(0xFF5DAF4B);
    canvas.drawCircle(crownC, rad, leaf);
    canvas.drawCircle(crownC + Offset(-rad * .6, rad * .25), rad * .62, leaf);
    canvas.drawCircle(crownC + Offset(rad * .6, rad * .25), rad * .62, leaf);
    final shown = min(rounds, _slots.length);
    for (var i = 0; i < shown; i++) {
      final p = crownC + _slots[i] * (rad * .95);
      canvas.drawCircle(p, 11, Paint()..color = const Color(0xFFFFB938));
      canvas.drawCircle(p + const Offset(-3, -3), 3, Paint()..color = Colors.white.withValues(alpha: .5));
    }
  }

  @override
  bool shouldRepaint(TreePainter old) => old.rounds != rounds;
}
