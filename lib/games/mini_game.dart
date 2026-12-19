import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/l10n/language.dart';
import '../features/progress/progress_cubit.dart';
import '../features/stickers/reward_screen.dart';
import 'round_controller.dart';

/// Everything Home needs to show a game tile and open the game.
/// Adding a game = a folder under games/ plus one entry in game_registry.dart.
class MiniGame {
  const MiniGame({
    required this.id,
    required this.title,
    required this.skill,
    required this.tileColor,
    required this.tileEdge,
    required this.tileInk,
    required this.art,
    required this.builder,
  });

  final String id;

  /// Game name shown on the tile (English, read by parents).
  final String title;

  /// The skill in the child's language, shown and spoken on the tile.
  final Phrase skill;
  final Color tileColor;
  final Color tileEdge;
  final Color tileInk;
  final Widget Function() art;
  final WidgetBuilder builder;
}

/// Saves the round, then opens the reward screen in place of the game.
Future<void> finishRound(
  BuildContext context, {
  required String gameId,
  required RoundController round,
  required List<String> words,
}) async {
  final result = await context.read<ProgressCubit>().finishRound(
    gameId: gameId,
    mistakes: round.mistakes,
    seconds: round.seconds,
    words: words.toSet().toList(),
  );
  if (!context.mounted) return;
  await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => RewardScreen(result: result)));
}

/// "Tap the" for English prompts.
const tapThe = Say('Tap the', 'Tap the', clip: 'tap_the');
