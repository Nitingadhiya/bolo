import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/content.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/squishy.dart';
import '../progress/progress_cubit.dart';

/// 24 slots: earned stickers in colour, the rest as grey outlines (FR-12).
class StickerBookScreen extends StatefulWidget {
  const StickerBookScreen({super.key});

  @override
  State<StickerBookScreen> createState() => _StickerBookScreenState();
}

class _StickerBookScreenState extends State<StickerBookScreen> {
  int _hop = -1;
  int _tick = 0;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressCubit>().state;
    final earned = progress.earnedSet;
    final lang = context.language;
    return Scaffold(
      backgroundColor: BoloColors.stickerRoom,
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
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [BoxShadow(color: Color(0xFFE1D6F2), offset: Offset(0, 3))],
                      ),
                      child: const Icon(Icons.home_rounded, color: BoloColors.ink),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(myStickers.of(lang).text, style: bolo(28, weight: FontWeight.w900)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                    child: Text('${earned.length} / ${stickers.length}', style: bolo(18, weight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFECE5F8), borderRadius: BorderRadius.circular(32)),
                  child: GridView.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      for (var i = 0; i < stickers.length; i++)
                        Squishy(
                          label: earned.contains(i) ? '${stickers[i].name.en.text} sticker' : 'Empty sticker slot',
                          onTap: () {
                            if (earned.contains(i)) {
                              setState(() {
                                _hop = i;
                                _tick++;
                              });
                              context.sayPhrase(stickers[i].name);
                            } else {
                              context.sayPhrase(playToWin);
                            }
                          },
                          child: _Slot(
                            sticker: stickers[i],
                            earned: earned.contains(i),
                            newest: progress.newest == i,
                            hopTick: _hop == i ? _tick : 0,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.sticker, required this.earned, required this.newest, required this.hopTick});

  final StickerDef sticker;
  final bool earned;
  final bool newest;
  final int hopTick;

  @override
  Widget build(BuildContext context) {
    if (!earned) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFC9C2DA), width: 3),
        ),
        child: const Icon(Icons.star_outline_rounded, color: Color(0xFFD3CDE2), size: 30),
      );
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(hopTick),
      tween: Tween(begin: hopTick == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, t, child) =>
          Transform.translate(offset: Offset(0, hopTick == 0 ? 0 : -14 * (1 - (2 * t - 1).abs())), child: child),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: newest ? Border.all(color: BoloColors.yellow, width: 4) : null,
          boxShadow: const [BoxShadow(color: Color(0xFFE1D6F2), offset: Offset(0, 4))],
        ),
        child: Icon(sticker.icon, color: Color(sticker.argb), size: 38),
      ),
    );
  }
}
