import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/painters/game_painters.dart';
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
import 'shape_sorter_logic.dart';

const shapeSorterId = 'shape_sorter';

class ShapeSorterScreen extends StatefulWidget {
  const ShapeSorterScreen({super.key, this.random});

  final Random? random;

  @override
  State<ShapeSorterScreen> createState() => _ShapeSorterScreenState();
}

class _ShapeSorterScreenState extends State<ShapeSorterScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<ShapeBoard> _boards;
  int _board = 0;
  int _placedTotal = 0;
  final Set<ShapeKind> _placed = {};
  ShapeKind? _selected;
  ShapeKind? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    // One controller task per shape placed: 5 in a round.
    _round = RoundController()..onIdle = _hintPrompt;
    _boards = ShapeSorterLogic.boards(context.read<ProgressCubit>().state.levelOf(shapeSorterId), _random);
    _board = 0;
    _placedTotal = 0;
    _placed.clear();
    _selected = null;
    _words.clear();
  }

  ShapeBoard get _current => _boards[_board];
  ShapeKind? get _nextShape => _current.shapes.where((s) => !_placed.contains(s)).firstOrNull;

  void _prompt({bool more = false}) {
    final lang = context.language;
    context.say([if (more) moreShapes.of(lang), putShapesHome.of(lang)]);
  }

  void _hintPrompt() {
    final next = _nextShape;
    if (next == null) return;
    final lang = context.language;
    context.say([shapeNames[next]!.of(lang), putShapesHome.of(lang)]);
  }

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

  void _select(ShapeKind kind) {
    if (!_round.started || _round.done || _round.busy) return;
    _round.armIdle();
    setState(() => _selected = _selected == kind ? null : kind);
    if (_selected != null) context.sayPhrase(shapeNames[kind]!);
  }

  void _tapHome(ShapeKind home) {
    final sel = _selected;
    if (sel != null) _check(sel, home);
  }

  Future<void> _check(ShapeKind shape, ShapeKind home) async {
    if (!_round.started || _round.done || _round.busy || _placed.contains(home)) return;
    final lang = context.language;
    final services = context.services;
    if (shape == home) {
      _words.add('shape.${shape.name}');
      services.sound.play(Sfx.chime);
      context.say([praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() {
        _placed.add(home);
        _placedTotal++;
        _selected = null;
      });
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      final boardDone = _current.shapes.every(_placed.contains);
      final finished = _round.advance();
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else if (boardDone) {
        setState(() {
          _board++;
          _placed.clear();
        });
        _prompt(more: true);
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(lang), shapeNames[shape]!.of(lang)]);
      setState(() {
        _selected = null;
        _wrong = shape;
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
    final sub = lang == AppLanguage.english ? '' : '${putShapesHome.of(lang).latin} · Put each shape in its home';
    return RoundScaffold(
      controller: _round,
      progress: _placedTotal,
      background: BoloColors.shapeRoom,
      accent: BoloColors.blue,
      accentDark: const Color(0xFF2F67C7),
      edge: const Color(0xFFC9D9F0),
      promptMain: Text(putShapesHome.of(lang).text),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: shapeSorterId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) {
            final board = _current;
            final n = board.shapes.length;
            final size = min(100.0, box.maxWidth / n - 12);
            final hintShape = _round.hint ? _nextShape : null;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, a) => SlideTransition(
                position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(a),
                child: child,
              ),
              child: Column(
                key: ValueKey(_board),
                children: [
                  SizedBox(
                    height: size + 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final kind in board.shapes)
                          SizedBox.square(
                            dimension: size,
                            child: _placed.contains(kind)
                                ? const SizedBox()
                                : Draggable<ShapeKind>(
                                    data: kind,
                                    onDragStarted: _round.armIdle,
                                    feedback: Transform.rotate(
                                      angle: -.08,
                                      child: SizedBox.square(
                                        dimension: size * 1.1,
                                        child: DecoratedBox(
                                          decoration: const BoxDecoration(
                                            boxShadow: [BoxShadow(color: Color(0x401F2A44), blurRadius: 14, offset: Offset(0, 12))],
                                          ),
                                          child: CustomPaint(painter: ShapePainter(kind, ShapeStyle.solid)),
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: .25,
                                      child: CustomPaint(painter: ShapePainter(kind, ShapeStyle.solid)),
                                    ),
                                    child: Squishy(
                                      label: '${shapeNames[kind]!.en.text} shape',
                                      onTap: () => _select(kind),
                                      child: Wobble(
                                        tick: _wrong == kind ? _wrongTick : 0,
                                        child: AnimatedScale(
                                          scale: _selected == kind ? 1.12 : 1,
                                          duration: const Duration(milliseconds: 150),
                                          child: CustomPaint(
                                            painter: ShapePainter(kind, ShapeStyle.solid, glow: hintShape == kind || _selected == kind),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned(left: 4, top: 8, child: Mithu(mood: _round.mood, size: 76)),
                        Positioned(
                          right: 0,
                          top: 28,
                          child: Text('Drag, or tap then tap its home', style: bolo(13, color: const Color(0xFF2C4F86))),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: size + 80,
                    decoration: BoxDecoration(color: const Color(0xFFDCE8FB), borderRadius: BorderRadius.circular(32)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final home in board.homes)
                          DragTarget<ShapeKind>(
                            onWillAcceptWithDetails: (_) => !_placed.contains(home),
                            onAcceptWithDetails: (d) => _check(d.data, home),
                            builder: (context, candidates, _) => Squishy(
                              label: '${shapeNames[home]!.en.text} home',
                              onTap: () => _tapHome(home),
                              child: Padding(
                                // A generous drop zone: a drop near the home counts.
                                padding: const EdgeInsets.all(14),
                                child: SizedBox.square(
                                  dimension: size,
                                  child: CustomPaint(
                                    painter: ShapePainter(
                                      home,
                                      _placed.contains(home) ? ShapeStyle.homeFilled : ShapeStyle.home,
                                      glow: candidates.isNotEmpty || hintShape == home,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
