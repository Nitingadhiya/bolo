import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/painters/mithu_painter.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/squishy.dart';
import '../../games/game_registry.dart';
import '../../games/mini_game.dart';
import '../daily/break_screen.dart';
import '../daily/daily_cubit.dart';
import '../daily/gift_overlay.dart';
import '../daily/tree_screen.dart';
import '../parent/parent_gate_screen.dart';
import '../progress/progress_cubit.dart';
import '../settings/settings_cubit.dart';
import '../stickers/sticker_book_screen.dart';

/// Home: Mithu, the week strip with the daily gift, Mithu's tree, a tile per
/// game, the locked Family Pass tile, stickers and a parent button.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MithuMood _mood = MithuMood.idle;
  bool _showGift = false;

  @override
  void initState() {
    super.initState();
    // Offer the daily gift once, the first time Home opens each day.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final daily = context.read<DailyCubit>();
      if (mounted && daily.state.giftWaiting(daily.now)) setState(() => _showGift = true);
    });
  }

  Future<void> _hello() async {
    setState(() => _mood = MithuMood.happy);
    context.sayPhrase(mithuHello);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _mood = MithuMood.idle);
  }

  void _push(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _open(MiniGame game) {
    final limit = context.read<SettingsCubit>().state.playLimitMinutes;
    if (context.services.timer.overLimit(limit)) {
      _push(const BreakScreen());
      return;
    }
    context.services.sound.play(Sfx.tap);
    context.sayPhrase(game.skill);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: game.builder));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.language;
    final progress = context.watch<ProgressCubit>().state;
    final daily = context.watch<DailyCubit>();
    final week = daily.state.week(daily.now);
    final today = daily.now.weekday - 1;
    final giftWaiting = daily.state.giftWaiting(daily.now);

    final tiles = <Widget>[
      for (final game in gameRegistry)
        Squishy(
          key: ValueKey('tile-${game.id}'),
          label: game.title,
          onTap: () => _open(game),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
            decoration: BoxDecoration(
              color: game.tileColor,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: game.tileEdge, offset: const Offset(0, 5))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(game.title, style: bolo(19, weight: FontWeight.w900, height: 1.1)),
                ),
                Text(game.skill.of(lang).text, style: bolo(15, color: game.tileInk)),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: FittedBox(child: game.art()),
                  ),
                ),
              ],
            ),
          ),
        ),
      Squishy(
        label: '$lockedGameCount more games, Family Pass, for grown-ups',
        onTap: () => _push(const ParentGateScreen(next: GateTarget.familyPass)),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFC3CDE0), width: 3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline_rounded, color: Color(0xFF34415F), size: 32),
              const SizedBox(height: 6),
              Text(
                '$lockedGameCount more games',
                style: bolo(16, weight: FontWeight.w900, color: const Color(0xFF34415F)),
              ),
              Text('Family Pass', style: bolo(13, color: BoloColors.inkSoft)),
            ],
          ),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: BoloColors.home,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Squishy(
                        label: 'Mithu says hello',
                        onTap: _hello,
                        child: Row(
                          children: [
                            Mithu(mood: _mood, size: 56),
                            const SizedBox(width: 6),
                            Text('Bolo', style: bolo(28, weight: FontWeight.w900)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Squishy(
                        key: const ValueKey('tree-button'),
                        label: "Mithu's tree, ${progress.totalRounds} mangoes",
                        onTap: () {
                          context.sayPhrase(mithuTree);
                          _push(const TreeScreen());
                        },
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(color: const Color(0xFFDDF3D8), borderRadius: BorderRadius.circular(14)),
                          child: Row(
                            children: [
                              const Icon(Icons.park_rounded, color: BoloColors.greenDark),
                              const SizedBox(width: 4),
                              Text(
                                '${progress.totalRounds}',
                                style: bolo(16, weight: FontWeight.w900, color: const Color(0xFF2F6B2A)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Squishy(
                        label: 'For grown-ups: press and hold',
                        onTap: () => _push(const ParentGateScreen(next: GateTarget.parentArea)),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(color: const Color(0xFFE3EAF4), borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.lock_outline_rounded, color: BoloColors.inkSoft),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // The week: a dot for each day played. Missing a day costs nothing.
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Column(
                              children: [
                                Text('MTWTFSS'[i], style: bolo(11, color: BoloColors.inkSoft)),
                                const SizedBox(height: 2),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: week[i] ? BoloColors.yellow : const Color(0xFFEEF1F6),
                                    border: i == today ? Border.all(color: BoloColors.ink, width: 2) : null,
                                  ),
                                  child: week[i] ? const Icon(Icons.star_rounded, size: 16, color: Colors.white) : null,
                                ),
                              ],
                            ),
                          ),
                        if (giftWaiting)
                          Squishy(
                            key: const ValueKey('gift-button'),
                            label: 'Daily gift',
                            onTap: () => setState(() => _showGift = true),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(color: BoloColors.red, borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.card_giftcard_rounded, color: BoloColors.yellow),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        const gap = 12.0;
                        final rows = (tiles.length / 2).ceil();
                        final w = (box.maxWidth - gap) / 2;
                        final h = (box.maxHeight - gap * (rows - 1)) / rows;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [for (final t in tiles) SizedBox(width: w, height: h, child: t)],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Squishy(
                    key: const ValueKey('stickers-button'),
                    label: 'My stickers, ${progress.earnedSet.length} of ${stickers.length}',
                    onTap: () {
                      context.sayPhrase(myStickers);
                      _push(const StickerBookScreen());
                    },
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(color: BoloColors.ink, borderRadius: BorderRadius.circular(22)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star_rounded, color: BoloColors.yellow, size: 30),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              myStickers.of(lang).text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: bolo(21, weight: FontWeight.w900, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFF34415F), borderRadius: BorderRadius.circular(99)),
                            child: Text('${progress.earnedSet.length} / ${stickers.length}', style: bolo(15, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showGift) GiftOverlay(onClose: () => setState(() => _showGift = false)),
          ],
        ),
      ),
    );
  }
}
