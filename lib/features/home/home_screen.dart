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
import '../parent/parent_gate_screen.dart';
import '../progress/progress_cubit.dart';
import '../settings/settings_cubit.dart';
import '../stickers/sticker_book_screen.dart';

/// Home: Mithu, one big tile per game, the locked Family Pass tile, the
/// sticker book and a small parent button (FR-1 to FR-3).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MithuMood _mood = MithuMood.idle;

  Future<void> _hello() async {
    setState(() => _mood = MithuMood.happy);
    context.sayPhrase(mithuHello);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _mood = MithuMood.idle);
  }

  void _open(MiniGame game) {
    context.services.sound.play(Sfx.tap);
    context.sayPhrase(game.skill);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: game.builder));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.language;
    final earned = context.watch<ProgressCubit>().state.earnedSet.length;
    return Scaffold(
      backgroundColor: BoloColors.home,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                        const SizedBox(width: 8),
                        Text('Bolo', style: bolo(30, weight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Squishy(
                    label: 'For grown-ups: press and hold',
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => const ParentGateScreen(next: GateTarget.parentArea))),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: const Color(0xFFE3EAF4), borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.lock_outline_rounded, color: BoloColors.inkSoft),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final game in gameRegistry) ...[
                Expanded(
                  child: Squishy(
                    key: ValueKey('tile-${game.id}'),
                    label: game.title,
                    onTap: () => _open(game),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      decoration: BoxDecoration(
                        color: game.tileColor,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: game.tileEdge, offset: const Offset(0, 6))],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(game.title, style: bolo(26, weight: FontWeight.w900, height: 1.1)),
                                ),
                                const SizedBox(height: 2),
                                Text(game.skill.of(lang).text, style: bolo(18, color: game.tileInk)),
                              ],
                            ),
                          ),
                          game.art(),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Squishy(
                label: '$lockedGameCount more games, Family Pass, for grown-ups',
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const ParentGateScreen(next: GateTarget.familyPass))),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFC3CDE0), width: 3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline_rounded, color: Color(0xFF34415F)),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          '$lockedGameCount more games · Family Pass',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: bolo(17, weight: FontWeight.w900, color: const Color(0xFF34415F)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Squishy(
                key: const ValueKey('stickers-button'),
                label: 'My stickers, $earned of ${stickers.length}',
                onTap: () {
                  context.sayPhrase(myStickers);
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StickerBookScreen()));
                },
                child: Container(
                  height: 64,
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
                        child: Text('$earned / ${stickers.length}', style: bolo(15, color: Colors.white)),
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
