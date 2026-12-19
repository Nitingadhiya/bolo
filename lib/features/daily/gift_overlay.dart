import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/painters/mithu_painter.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/squishy.dart';
import '../progress/progress_cubit.dart';
import 'daily_cubit.dart';

/// The once-a-day gift: a bonus sticker and the word of the day.
class GiftOverlay extends StatefulWidget {
  const GiftOverlay({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<GiftOverlay> createState() => _GiftOverlayState();
}

class _GiftOverlayState extends State<GiftOverlay> {
  int? _sticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.sayPhrase(giftForYou);
    });
  }

  Future<void> _open() async {
    if (_sticker != null) return;
    final daily = context.read<DailyCubit>();
    final progress = context.read<ProgressCubit>();
    final services = context.services;
    final lang = context.language;
    if (!await daily.openGift()) return widget.onClose();
    final index = await progress.awardBonusSticker();
    if (!mounted) return;
    setState(() => _sticker = index);
    services.sound.play(Sfx.fanfare);
    final word = wordOfTheDay(daily.now);
    context.say([newSticker.of(lang), stickers[index].name.of(lang), todaysWord.of(lang), word.name.of(lang)]);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.language;
    final word = wordOfTheDay(context.read<DailyCubit>().now);
    final opened = _sticker != null;
    return Positioned.fill(
      child: ColoredBox(
        color: BoloColors.ink.withValues(alpha: .55),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: BoloColors.rewardRoom, borderRadius: BorderRadius.circular(32)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Mithu(mood: MithuMood.happy, size: 60),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(giftForYou.of(lang).text, style: bolo(24, weight: FontWeight.w900)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Squishy(
                  key: const ValueKey('gift-box'),
                  label: opened ? 'Your bonus sticker: ${stickers[_sticker!].name.en.text}' : 'Open the gift',
                  onTap: _open,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: opened
                        ? Container(
                            key: const ValueKey('open'),
                            width: 150,
                            height: 150,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Icon(stickers[_sticker!].icon, size: 90, color: Color(stickers[_sticker!].argb)),
                          )
                        : Container(
                            key: const ValueKey('closed'),
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(color: BoloColors.red, borderRadius: BorderRadius.circular(28)),
                            child: const Icon(Icons.card_giftcard_rounded, size: 96, color: BoloColors.yellow),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                if (opened) ...[
                  Text(todaysWord.of(lang).text, style: bolo(16, color: const Color(0xFF6B5320))),
                  const SizedBox(height: 6),
                  Squishy(
                    label: 'Say the word again',
                    onTap: () => context.sayPhrase(word.name),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(word.icon, color: Color(word.argb), size: 40),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(word.name.of(lang).text, style: bolo(26, weight: FontWeight.w900)),
                                if (lang != AppLanguage.english)
                                  Text('${word.name.of(lang).latin} · ${word.name.en.text}', style: bolo(13, color: BoloColors.inkSoft)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const ValueKey('gift-close'),
                    style: FilledButton.styleFrom(backgroundColor: BoloColors.ink, minimumSize: const Size(200, 56)),
                    onPressed: widget.onClose,
                    child: Text(
                      playMore.of(lang).text,
                      style: bolo(20, weight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                ] else
                  Text('Tap the gift!', style: bolo(16, color: const Color(0xFF6B5320))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
