import 'package:flutter/material.dart';

import '../core/l10n/content.dart';
import '../core/l10n/language.dart';
import '../core/painters/game_painters.dart';
import 'color_splash/color_splash_screen.dart';
import 'count_fruits/count_fruits_screen.dart';
import 'letter_match/letter_match_screen.dart';
import 'memory_match/memory_match_screen.dart';
import 'odd_one_out/odd_one_out_screen.dart';
import 'mini_game.dart';
import 'shape_sorter/shape_sorter_screen.dart';
import 'sort_baskets/sort_baskets_screen.dart';
import 'word_hunt/word_hunt_screen.dart';

/// The games on the home screen, in order. To add a game, add its folder
/// under games/ and one entry here.
final List<MiniGame> gameRegistry = [
  MiniGame(
    id: colorSplashId,
    title: 'Color Splash',
    skill: const Phrase(gu: Say('રંગ', 'rang'), hi: Say('रंग', 'rang'), en: Say('Colours', 'Colours')),
    tileColor: const Color(0xFFFFE1DB),
    tileEdge: const Color(0xFFF5C3B8),
    tileInk: const Color(0xFF7A3B2E),
    art: () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in [gameColors[0], gameColors[1]])
          SizedBox(width: 44, height: 110, child: CustomPaint(painter: BalloonPainter(Color(c.argb), Color(c.dark)))),
      ],
    ),
    builder: (_) => const ColorSplashScreen(),
  ),
  MiniGame(
    id: shapeSorterId,
    title: 'Shape Sorter',
    skill: const Phrase(gu: Say('આકાર', 'aakaar'), hi: Say('आकार', 'aakaar'), en: Say('Shapes', 'Shapes')),
    tileColor: const Color(0xFFDCEAFF),
    tileEdge: const Color(0xFFBCD3F5),
    tileInk: const Color(0xFF2C4F86),
    art: () => SizedBox(
      width: 100,
      height: 90,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            top: 0,
            width: 46,
            height: 46,
            child: CustomPaint(painter: ShapePainter(ShapeKind.circle, ShapeStyle.solid)),
          ),
          const Positioned(
            right: 0,
            top: 0,
            width: 46,
            height: 46,
            child: CustomPaint(painter: ShapePainter(ShapeKind.square, ShapeStyle.solid)),
          ),
          const Positioned(
            left: 26,
            bottom: 0,
            width: 48,
            height: 48,
            child: CustomPaint(painter: ShapePainter(ShapeKind.triangle, ShapeStyle.solid)),
          ),
        ],
      ),
    ),
    builder: (_) => const ShapeSorterScreen(),
  ),
  MiniGame(
    id: countFruitsId,
    title: 'Count the Fruits',
    skill: const Phrase(gu: Say('ગણતરી', 'ganatri'), hi: Say('गिनती', 'ginti'), en: Say('Counting', 'Counting')),
    tileColor: const Color(0xFFDDF3D8),
    tileEdge: const Color(0xFFBEE2B6),
    tileInk: const Color(0xFF2F6B2A),
    art: () => const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 50, height: 54, child: CustomPaint(painter: FruitPainter(FruitKind.mango))),
        SizedBox(width: 50, height: 54, child: CustomPaint(painter: FruitPainter(FruitKind.banana))),
      ],
    ),
    builder: (_) => const CountFruitsScreen(),
  ),
  MiniGame(
    id: wordHuntId,
    title: 'Word Hunt',
    skill: const Phrase(gu: Say('શબ્દો', 'shabdo'), hi: Say('शब्द', 'shabd'), en: Say('Words', 'Words')),
    tileColor: const Color(0xFFFFEFC2),
    tileEdge: const Color(0xFFF1D995),
    tileInk: const Color(0xFF7A5200),
    art: () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(stickers[0].icon, color: Color(stickers[0].argb), size: 46),
        Icon(stickers[5].icon, color: Color(stickers[5].argb), size: 46),
      ],
    ),
    builder: (_) => const WordHuntScreen(),
  ),
  MiniGame(
    id: letterMatchId,
    title: 'Letter Match',
    skill: const Phrase(gu: Say('અક્ષર', 'akshar'), hi: Say('अक्षर', 'akshar'), en: Say('Letters', 'Letters')),
    tileColor: const Color(0xFFD9ECFF),
    tileEdge: const Color(0xFFB7D3F2),
    tileInk: const Color(0xFF1F4FAA),
    art: () => SizedBox(
      width: 110,
      height: 64,
      child: CustomPaint(
        painter: _TileLinePainter(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ક',
              style: TextStyle(fontFamily: 'BalooBhai2', fontSize: 40, fontWeight: FontWeight.w800, color: Color(0xFFE5484D)),
            ),
            Icon(stickers[14].icon, color: Color(stickers[14].argb), size: 40),
          ],
        ),
      ),
    ),
    builder: (_) => const LetterMatchScreen(),
  ),
  MiniGame(
    id: memoryMatchId,
    title: 'Memory Match',
    skill: const Phrase(gu: Say('જોડી', 'jodi'), hi: Say('जोड़ी', 'jodi'), en: Say('Pairs', 'Pairs')),
    tileColor: const Color(0xFFE9E1FF),
    tileEdge: const Color(0xFFD0C2F5),
    tileInk: const Color(0xFF5B3A99),
    art: () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final up in [true, false])
          Container(
            width: 40,
            height: 52,
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: up ? Colors.white : const Color(0xFFB57BF2), borderRadius: BorderRadius.circular(10)),
            child: Icon(up ? stickers[1].icon : Icons.question_mark_rounded, color: up ? Color(stickers[1].argb) : Colors.white, size: 26),
          ),
      ],
    ),
    builder: (_) => const MemoryMatchScreen(),
  ),
  MiniGame(
    id: oddOneOutId,
    title: 'Odd One Out',
    skill: const Phrase(gu: Say('અલગ', 'alag'), hi: Say('अलग', 'alag'), en: Say('Different', 'Different')),
    tileColor: const Color(0xFFFFE9C9),
    tileEdge: const Color(0xFFF2D3A2),
    tileInk: const Color(0xFF8A4B00),
    art: () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final i in [1, 1, 4]) Icon(stickers[i].icon, color: Color(stickers[i].argb), size: 36),
      ],
    ),
    builder: (_) => const OddOneOutScreen(),
  ),
  MiniGame(
    id: sortBasketsId,
    title: 'Sort the Baskets',
    skill: const Phrase(gu: Say('ગોઠવો', 'gothvo'), hi: Say('छाँटो', 'chhaanto'), en: Say('Sorting', 'Sorting')),
    tileColor: const Color(0xFFDDF3D8),
    tileEdge: const Color(0xFFBEE2B6),
    tileInk: const Color(0xFF2F6B2A),
    art: () => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Icon(Icons.toys_rounded, color: Color(0xFFF2545B), size: 34),
        for (final c in [gameColors[0], gameColors[1]])
          SizedBox(width: 44, height: 44, child: CustomPaint(painter: BasketPainter(Color(c.argb), Color(c.dark)))),
      ],
    ),
    builder: (_) => const SortBasketsScreen(),
  ),
];

/// How many games the full Family Pass adds (12 in the game plan).
const lockedGameCount = 12 - 8;

class _TileLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset(size.width * .3, size.height * .5),
    Offset(size.width * .66, size.height * .5),
    Paint()
      ..color = const Color(0xFF1F2A44)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_TileLinePainter old) => false;
}
