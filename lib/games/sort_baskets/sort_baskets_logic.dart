import 'dart:math';

import 'package:flutter/material.dart' show IconData, Icons;

import '../../core/l10n/content.dart';

class SortToy {
  const SortToy(this.icon, this.colour);

  final IconData icon;
  final GameColor colour;
}

class SortBoard {
  const SortBoard(this.baskets, this.toys);

  final List<GameColor> baskets;
  final List<SortToy> toys;
}

const _toyIcons = <IconData>[
  Icons.toys_rounded,
  Icons.sports_soccer_rounded,
  Icons.directions_car_rounded,
  Icons.star_rounded,
  Icons.favorite_rounded,
  Icons.pets_rounded,
  Icons.local_florist_rounded,
  Icons.icecream_rounded,
];

/// Level 1: 2 baskets, 4 toys; level 2: 2 baskets, 6 toys;
/// level 3: 3 baskets, 6 toys. Each basket gets at least one toy.
abstract final class SortBasketsLogic {
  static (int baskets, int toys) spec(int level) => switch (level) {
    1 => (2, 4),
    2 => (2, 6),
    _ => (3, 6),
  };

  static SortBoard board(int level, Random random) {
    final (b, t) = spec(level);
    final baskets = ([...gameColors.take(6)]..shuffle(random)).take(b).toList();
    final colours = [for (var i = 0; i < t; i++) baskets[i % b]]..shuffle(random);
    final icons = [..._toyIcons]..shuffle(random);
    return SortBoard(baskets, [for (var i = 0; i < t; i++) SortToy(icons[i % icons.length], colours[i])]);
  }
}
