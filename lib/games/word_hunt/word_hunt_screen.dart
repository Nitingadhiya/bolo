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
import '../color_splash/color_splash_screen.dart' show Wobble;
import '../mini_game.dart';
import '../round_controller.dart';
import 'word_hunt_logic.dart';

const wordHuntId = 'word_hunt';

/// "Where is the sun?": find the picture of the spoken word.
class WordHuntScreen extends StatefulWidget {
  const WordHuntScreen({super.key, this.random});

  final Random? random;

  @override
  State<WordHuntScreen> createState() => _WordHuntScreenState();
}

class _WordHuntScreenState extends State<WordHuntScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<WordTask> _tasks;
  String? _found;
  String? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = RoundController()..onIdle = _prompt;
    _tasks = WordHuntLogic.tasks(context.read<ProgressCubit>().state.levelOf(wordHuntId), _random);
    _found = null;
    _words.clear();
  }

  WordTask get _task => _tasks[_round.task];

  List<Say> _parts() {
    final lang = context.language;
    final word = _task.target.name.of(lang);
    return lang == AppLanguage.english ? [whereIs.en, word] : [word, whereIs.of(lang)];
  }

  void _prompt() => context.say(_parts());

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

  Future<void> _tap(StickerDef card) async {
    if (!_round.started || _round.done || _round.busy) return;
    final lang = context.language;
    final services = context.services;
    if (card.id == _task.target.id) {
      _words.add('word.${card.id}');
      services.sound.play(Sfx.chime);
      context.say([card.name.of(lang), praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() => _found = card.id);
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      final finished = _round.advance();
      setState(() => _found = null);
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (mounted) _prompt();
      }
    } else {
      services.sound.play(Sfx.boop);
      // Name what was tapped, then ask again: every tap teaches a word.
      context.say([card.name.of(lang), tryAgain.of(lang), ..._parts()]);
      setState(() {
        _wrong = card.id;
        _wrongTick++;
      });
      _round.wrong();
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
    final word = _task.target.name.of(lang);
    final main = lang == AppLanguage.english ? '${whereIs.en.text} ${word.text}?' : '${word.text} ${whereIs.of(lang).text}';
    final sub = lang == AppLanguage.english ? '' : '${word.latin} ${whereIs.of(lang).latin} · Where is the ${_task.target.name.en.text}?';
    return RoundScaffold(
      controller: _round,
      background: const Color(0xFFFFF8E8),
      accent: const Color(0xFFE8A317),
      accentDark: const Color(0xFFB87D00),
      edge: const Color(0xFFF1E1B8),
      promptMain: Text(main),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: wordHuntId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) {
          final cards = _task.cards;
          final cols = cards.length <= 2 ? 1 : 2;
          return Column(
            children: [
              Expanded(
                child: GridView.count(
                  crossAxisCount: cols,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: cols == 1 ? 1.6 : 1,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final card in cards)
                      Squishy(
                        key: ValueKey('card-${card.id}'),
                        label: card.name.en.text,
                        onTap: () => _tap(card),
                        child: Wobble(
                          tick: _wrong == card.id ? _wrongTick : 0,
                          child: AnimatedScale(
                            scale: _found == card.id ? 1.08 : 1,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                border: _found == card.id ? Border.all(color: BoloColors.greenDark, width: 5) : null,
                                boxShadow: [
                                  const BoxShadow(color: Color(0xFFF1E1B8), offset: Offset(0, 6)),
                                  if (_round.hint && card.id == _task.target.id)
                                    const BoxShadow(color: Color(0xFFFFBE28), blurRadius: 24, spreadRadius: 3),
                                ],
                              ),
                              child: FittedBox(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Icon(card.icon, color: Color(card.argb), size: 96),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  Mithu(mood: _round.mood, size: 70),
                  const Spacer(),
                  Text('Level ${context.read<ProgressCubit>().state.levelOf(wordHuntId)}', style: bolo(13, color: const Color(0xFF6B5320))),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
