import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/round_scaffold.dart';
import '../../core/widgets/squishy.dart';
import '../../features/progress/progress_cubit.dart';
import '../../features/settings/settings_cubit.dart';
import '../mini_game.dart';
import '../round_controller.dart';
import 'memory_match_logic.dart';

const memoryMatchId = 'memory_match';

/// Turn two cards; a matching pair stays face up. Every card says its word.
class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key, this.random});

  final Random? random;

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<StickerDef> _deck;
  final Set<int> _matched = {};
  final List<int> _open = [];
  int _misses = 0;
  bool _locked = false;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final level = context.read<ProgressCubit>().state.levelOf(memoryMatchId);
    _deck = MemoryMatchLogic.deck(level, _random);
    _round = RoundController(tasks: _deck.length ~/ 2)..onIdle = _prompt;
    _matched.clear();
    _open.clear();
    _misses = 0;
    _locked = false;
    _words.clear();
  }

  void _prompt() => context.sayPhrase(findPairs);

  void _start() {
    _round.start();
    _prompt();
  }

  void _restart() {
    setState(() {
      _round.dispose();
      _newRound();
    });
    _start();
  }

  Future<void> _flip(int index) async {
    if (!_round.started || _round.done || _locked || _matched.contains(index) || _open.contains(index)) return;
    _round.armIdle();
    final services = context.services;
    final lang = context.language;
    services.sound.play(Sfx.tap);
    context.sayPhrase(_deck[index].name);
    setState(() => _open.add(index));
    if (_open.length < 2) return;

    final a = _open[0], b = _open[1];
    _locked = true;
    if (_deck[a].id == _deck[b].id) {
      _words.add('word.${_deck[a].id}');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      services.sound.play(Sfx.chime);
      context.say([_deck[a].name.of(lang), praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() {
        _matched.addAll([a, b]);
        _open.clear();
      });
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      _locked = false;
      if (_round.advance()) {
        _round.mistakes = MemoryMatchLogic.mistakes(_misses, _deck.length ~/ 2);
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      }
    } else {
      _misses++;
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      setState(() {
        _open.clear();
        _locked = false;
      });
    }
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.language;
    final sub = lang == AppLanguage.english ? '' : '${findPairs.of(lang).latin} · Find the pairs';
    final cols = _deck.length <= 6 ? 2 : (_deck.length <= 8 ? 2 : 3);
    return RoundScaffold(
      controller: _round,
      background: const Color(0xFFF2EEFF),
      accent: BoloColors.purple,
      accentDark: const Color(0xFF8A55C9),
      edge: const Color(0xFFDCD2F5),
      promptMain: Text(findPairs.of(lang).text),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: memoryMatchId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) => Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final rows = (_deck.length / cols).ceil();
                  const gap = 12.0;
                  final w = (box.maxWidth - gap * (cols - 1)) / cols;
                  final h = (box.maxHeight - gap * (rows - 1)) / rows;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < _deck.length; i++)
                        SizedBox(
                          width: w,
                          height: h,
                          child: Squishy(
                            key: ValueKey('mm-$i'),
                            label: _open.contains(i) || _matched.contains(i) ? _deck[i].name.en.text : 'Card ${i + 1}',
                            onTap: () => _flip(i),
                            child: _Card(
                              sticker: _deck[i],
                              faceUp: _open.contains(i) || _matched.contains(i),
                              matched: _matched.contains(i),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Mithu(mood: _round.mood, size: 64),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.sticker, required this.faceUp, required this.matched});

  final StickerDef sticker;
  final bool faceUp;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 250),
      // Cards fill their cell, face up or face down.
      layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, a) => AnimatedBuilder(
        animation: a,
        builder: (context, c) => Transform.scale(scaleX: a.value, scaleY: 1, child: c),
        child: child,
      ),
      child: faceUp
          ? Container(
              key: const ValueKey('up'),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: matched ? Border.all(color: BoloColors.greenDark, width: 4) : null,
                boxShadow: const [BoxShadow(color: Color(0xFFDCD2F5), offset: Offset(0, 5))],
              ),
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Icon(sticker.icon, color: Color(sticker.argb), size: 72),
                ),
              ),
            )
          : Container(
              key: const ValueKey('down'),
              decoration: BoxDecoration(
                color: BoloColors.purple,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [BoxShadow(color: Color(0xFF8A55C9), offset: Offset(0, 5))],
              ),
              child: const Center(child: Icon(Icons.question_mark_rounded, color: Colors.white, size: 44)),
            ),
    );
  }
}
