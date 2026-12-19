import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/services.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/round_scaffold.dart';
import '../../core/widgets/squishy.dart';
import '../../features/progress/progress_cubit.dart';
import '../../features/settings/settings_cubit.dart';
import '../color_splash/color_splash_screen.dart' show Wobble;
import '../mini_game.dart';
import '../round_controller.dart';
import 'sort_baskets_logic.dart';

const sortBasketsId = 'sort_baskets';

/// Drag each toy into the basket of its colour, or tap a toy then a basket.
class SortBasketsScreen extends StatefulWidget {
  const SortBasketsScreen({super.key, this.random});

  final Random? random;

  @override
  State<SortBasketsScreen> createState() => _SortBasketsScreenState();
}

class _SortBasketsScreenState extends State<SortBasketsScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late SortBoard _board;
  final Set<int> _sorted = {};
  int? _selected;
  int? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _board = SortBasketsLogic.board(context.read<ProgressCubit>().state.levelOf(sortBasketsId), _random);
    _round = RoundController(tasks: _board.toys.length)..onIdle = _prompt;
    _sorted.clear();
    _selected = null;
    _words.clear();
  }

  void _prompt() => context.sayPhrase(sortByColour);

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

  void _select(int toy) {
    if (!_round.started || _round.done || _round.busy) return;
    _round.armIdle();
    setState(() => _selected = _selected == toy ? null : toy);
    if (_selected != null) context.sayPhrase(_board.toys[toy].colour.name);
  }

  Future<void> _put(int toy, GameColor basket) async {
    if (!_round.started || _round.done || _round.busy || _sorted.contains(toy)) return;
    final lang = context.language;
    final services = context.services;
    final colour = _board.toys[toy].colour;
    if (colour.id == basket.id) {
      _words.add('color.${colour.id}');
      services.sound.play(Sfx.chime);
      context.say([colour.name.of(lang), praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() {
        _sorted.add(toy);
        _selected = null;
      });
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      if (_round.advance()) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(lang), colour.name.of(lang)]);
      setState(() {
        _selected = null;
        _wrong = toy;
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
    final sub = lang == AppLanguage.english ? '' : '${sortByColour.of(lang).latin} · Sort the toys by colour';
    return RoundScaffold(
      controller: _round,
      progress: _sorted.length,
      background: const Color(0xFFEAF7E4),
      accent: const Color(0xFF3E9B52),
      accentDark: const Color(0xFF2C7A3D),
      edge: const Color(0xFFC6E3BE),
      promptMain: Text(sortByColour.of(lang).text, style: const TextStyle(fontSize: 21)),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: sortBasketsId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) {
          final hintToy = _round.hint ? List.generate(_board.toys.length, (i) => i).where((i) => !_sorted.contains(i)).firstOrNull : null;
          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (var i = 0; i < _board.toys.length; i++)
                        SizedBox(
                          width: 92,
                          height: 92,
                          child: _sorted.contains(i)
                              ? const SizedBox()
                              : Draggable<int>(
                                  data: i,
                                  onDragStarted: _round.armIdle,
                                  feedback: _Toy(toy: _board.toys[i], lifted: true),
                                  childWhenDragging: Opacity(opacity: .25, child: _Toy(toy: _board.toys[i])),
                                  child: Squishy(
                                    key: ValueKey('toy-$i'),
                                    label: '${_board.toys[i].colour.name.en.text} toy',
                                    onTap: () => _select(i),
                                    child: Wobble(
                                      tick: _wrong == i ? _wrongTick : 0,
                                      child: _Toy(toy: _board.toys[i], lifted: _selected == i, glow: hintToy == i),
                                    ),
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Mithu(mood: _round.mood, size: 64),
                  for (final basket in _board.baskets)
                    Expanded(
                      child: DragTarget<int>(
                        onAcceptWithDetails: (d) => _put(d.data, basket),
                        builder: (context, candidates, _) => Squishy(
                          key: ValueKey('basket-${basket.id}'),
                          label: '${basket.name.en.text} basket',
                          onTap: () {
                            final s = _selected;
                            if (s != null) _put(s, basket);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: SizedBox(
                              height: 120,
                              child: CustomPaint(
                                painter: BasketPainter(
                                  Color(basket.argb),
                                  Color(basket.dark),
                                  filled: _sorted.where((t) => _board.toys[t].colour.id == basket.id).length,
                                  highlight: candidates.isNotEmpty || (hintToy != null && _board.toys[hintToy].colour.id == basket.id),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Toy extends StatelessWidget {
  const _Toy({required this.toy, this.lifted = false, this.glow = false});

  final SortToy toy;
  final bool lifted;
  final bool glow;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: lifted ? 1.12 : 1,
    duration: const Duration(milliseconds: 150),
    child: Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: lifted ? .2 : .08),
            blurRadius: lifted ? 14 : 2,
            offset: Offset(0, lifted ? 10 : 3),
          ),
          if (glow) const BoxShadow(color: Color(0xFFFFBE28), blurRadius: 22, spreadRadius: 3),
        ],
      ),
      child: Icon(toy.icon, color: Color(toy.colour.argb), size: 62),
    ),
  );
}

/// A woven basket in one colour, with small balls showing toys put in it.
class BasketPainter extends CustomPainter {
  const BasketPainter(this.colour, this.dark, {this.filled = 0, this.highlight = false});

  final Color colour;
  final Color dark;
  final int filled;
  final bool highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final top = h * .3;
    if (highlight) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, top - 10, w, h, const Radius.circular(18)),
        Paint()
          ..color = const Color(0xFFFFBE28).withValues(alpha: .6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    for (var i = 0; i < min(filled, 4); i++) {
      canvas.drawCircle(Offset(w * (.3 + .13 * i), top + 2), w * .09, Paint()..color = dark.withValues(alpha: .8));
    }
    final body = Path()
      ..moveTo(0, top)
      ..lineTo(w, top)
      ..lineTo(w * .88, h)
      ..lineTo(w * .12, h)
      ..close();
    canvas.drawPath(body, Paint()..color = colour);
    final weave = Paint()
      ..color = dark
      ..strokeWidth = 3;
    for (var y = top + 16; y < h - 6; y += 16) {
      canvas.drawLine(Offset(w * .06, y), Offset(w * .94, y), weave);
    }
    canvas.drawRRect(RRect.fromLTRBR(-4, top - 8, w + 4, top + 6, const Radius.circular(7)), Paint()..color = dark);
  }

  @override
  bool shouldRepaint(BasketPainter old) => old.filled != filled || old.highlight != highlight || old.colour != colour;
}
