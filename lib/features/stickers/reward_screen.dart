import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/painters/mithu_painter.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/squishy.dart';
import '../daily/daily_cubit.dart';
import '../progress/progress_cubit.dart';
import 'sticker_book_screen.dart';

/// Shown after every round: a new sticker and a short celebration (FR-11).
class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.result});

  final RoundResult result;

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  int _hop = 0;

  StickerDef get _sticker => stickers[widget.result.stickerIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lang = context.language;
      context.services.sound.play(Sfx.fanfare);
      context.say([praises.first.of(lang), newSticker.of(lang), _sticker.name.of(lang), if (widget.result.newHat != null) newHat.of(lang)]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.language;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Scaffold(
      backgroundColor: BoloColors.rewardRoom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Mithu(mood: MithuMood.happy, size: 72),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(praises.first.of(lang).text, style: bolo(44, weight: FontWeight.w900)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Squishy(
                      label: 'Your new sticker: ${_sticker.name.en.text}',
                      onTap: () {
                        setState(() => _hop++);
                        context.services.sound.play(Sfx.tap);
                        context.sayPhrase(_sticker.name);
                      },
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_hop),
                        tween: Tween(begin: reduce ? 1 : .6, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (context, s, child) => Transform.scale(scale: s, child: child),
                        child: Container(
                          width: 230,
                          height: 230,
                          decoration: const BoxDecoration(color: Color(0xFFFFE3A3), shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Icon(_sticker.icon, size: 110, color: Color(_sticker.argb)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${newSticker.of(lang).text} ${_sticker.name.of(lang).text}',
                      textAlign: TextAlign.center,
                      style: bolo(20, color: const Color(0xFF6B5320)),
                    ),
                    if (widget.result.newHat != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Squishy(
                          key: const ValueKey('wear-hat'),
                          label: 'A new hat for Mithu: ${hats[widget.result.newHat!].name}. Wear it',
                          onTap: () => context.read<DailyCubit>().wearHat(widget.result.newHat!),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Mithu(size: 56, hat: widget.result.newHat),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(newHat.of(lang).text, style: bolo(20, weight: FontWeight.w900)),
                                      Text('Tap to put it on Mithu', maxLines: 2, style: bolo(13, color: BoloColors.inkSoft)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (widget.result.newLevel > widget.result.oldLevel)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('Level ${widget.result.newLevel}!', style: bolo(16, color: const Color(0xFF6B5320))),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  Squishy(
                    label: 'My stickers',
                    onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const StickerBookScreen())),
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [BoxShadow(color: Color(0xFFEEDBB2), offset: Offset(0, 6))],
                      ),
                      child: const Icon(Icons.star_rounded, color: BoloColors.yellow, size: 44),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Squishy(
                      key: const ValueKey('play-more'),
                      label: 'Play more',
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        height: 88,
                        decoration: BoxDecoration(color: BoloColors.ink, borderRadius: BorderRadius.circular(28)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_arrow_rounded, color: BoloColors.yellow, size: 34),
                            const SizedBox(width: 8),
                            Text(
                              playMore.of(lang).text,
                              style: bolo(24, weight: FontWeight.w900, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
