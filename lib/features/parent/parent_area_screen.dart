import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../games/game_registry.dart';
import '../daily/daily_cubit.dart';
import '../progress/progress_cubit.dart';
import '../settings/settings_cubit.dart';
import 'family_pass_screen.dart';

/// Turns a practised word key back into words in [lang].
Say? wordFor(String key, AppLanguage lang) {
  final parts = key.split('.');
  if (parts.length != 2) return null;
  final id = parts[1];
  return switch (parts[0]) {
    'color' => gameColors.where((c) => c.id == id).firstOrNull?.name.of(lang),
    'shape' => shapeNames.entries.where((e) => e.key.name == id).firstOrNull?.value.of(lang),
    'num' => int.tryParse(id) == null ? null : numberNames[int.parse(id).clamp(0, 10)].of(lang),
    'fruit' => fruitNames.entries.where((e) => e.key.name == id).firstOrNull?.value.of(lang),
    'word' => stickers.where((s) => s.id == id).firstOrNull?.name.of(lang),
    _ => null,
  };
}

/// Language, the weekly report, the Family Pass, sound and reset (FR-15).
class ParentAreaScreen extends StatelessWidget {
  const ParentAreaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final progress = context.watch<ProgressCubit>().state;
    final lang = settings.language;
    final week = progress.lastWeek(DateTime.now());
    final minutes = (week.fold<int>(0, (s, r) => s + r.seconds) / 60).round();
    final words = <String>{for (final r in week) ...r.words}.toList();
    final shown = words.map((w) => wordFor(w, lang)).whereType<Say>().toList();
    final survey = context.services.survey.counts;
    final daily = context.watch<DailyCubit>();
    final daysPlayed = daily.state.daysThisWeek(daily.now);

    return Scaffold(
      backgroundColor: BoloColors.parentRoom,
      appBar: AppBar(
        backgroundColor: BoloColors.parentRoom,
        automaticallyImplyLeading: false,
        title: Text('Parent settings', style: bolo(24, weight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: BoloColors.ink),
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Done', style: bolo(16, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Card(
            children: [
              _label('Language your child plays in'),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final l in AppLanguage.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Material(
                          color: l == lang ? BoloColors.ink : const Color(0xFFEEF1F6),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            key: ValueKey('lang-${l.code}'),
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.read<SettingsCubit>().setLanguage(l),
                            child: Semantics(
                              selected: l == lang,
                              button: true,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: 56),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        l.nativeName,
                                        style: bolo(17, weight: FontWeight.w900, color: l == lang ? Colors.white : BoloColors.ink),
                                      ),
                                      Text(
                                        l.englishName,
                                        style: bolo(12, weight: FontWeight.w700, color: l == lang ? Colors.white : BoloColors.inkSoft),
                                      ),
                                    ],
                                  ),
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
          ),
          _Card(
            children: [
              Row(
                children: [
                  Expanded(child: _label('Last 7 days')),
                  Text('${week.length} rounds · $minutes min', style: bolo(13, color: BoloColors.inkSoft)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                shown.isEmpty ? 'No games played yet this week.' : 'Practised ${shown.length} ${lang.englishName} words',
                style: bolo(18, weight: FontWeight.w900),
              ),
              if (shown.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final w in shown)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFEEF6EC), borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          lang == AppLanguage.english ? w.text : '${w.text} ${w.latin}',
                          style: bolo(15, color: const Color(0xFF24572C)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE8F7EC),
                    foregroundColor: const Color(0xFF1F6B35),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: () async {
                    final text =
                        'This week on Bolo: ${week.length} rounds, practised ${shown.length} ${lang.englishName} words: ${shown.map((w) => w.text).join(', ')}';
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Report copied. Paste it in a message to family.')));
                    }
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text('Share with Nani and Dada', style: bolo(15, color: const Color(0xFF1F6B35))),
                ),
              ],
              const SizedBox(height: 10),
              for (final game in gameRegistry)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(game.title, style: bolo(15, weight: FontWeight.w700)),
                      ),
                      for (var i = 1; i <= 3; i++)
                        Container(
                          width: 22,
                          height: 8,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: i <= progress.levelOf(game.id) ? BoloColors.blue : const Color(0xFFDCE3EE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      SizedBox(
                        width: 62,
                        child: Text(
                          'Level ${progress.levelOf(game.id)}',
                          textAlign: TextAlign.right,
                          style: bolo(13, color: BoloColors.inkSoft),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Material(
            color: BoloColors.ink,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FamilyPassScreen())),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: BoloColors.yellow, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bolo Family Pass',
                            style: bolo(18, weight: FontWeight.w900, color: Colors.white),
                          ),
                          Text(
                            'All 12 games, Gujarati and Hindi, festival packs, no ads',
                            style: bolo(14, weight: FontWeight.w700, color: const Color(0xFFC8D2E6)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            children: [
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: settings.soundOn,
                  activeTrackColor: BoloColors.greenDark,
                  onChanged: (v) => context.read<SettingsCubit>().setSound(v),
                  title: Text('Sound', style: bolo(16)),
                  subtitle: Text(
                    'Music and effects. The voice always stays on.',
                    style: bolo(13, weight: FontWeight.w700, color: BoloColors.inkSoft),
                  ),
                ),
              ),
            ],
          ),
          _Card(
            children: [
              _label('Play time'),
              const SizedBox(height: 6),
              Text('Played on $daysPlayed of 7 days this week', style: bolo(16)),
              const SizedBox(height: 10),
              Text(
                'Mithu suggests a break after',
                style: bolo(14, weight: FontWeight.w700, color: BoloColors.inkSoft),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in SettingsState.limitChoices)
                    ChoiceChip(
                      key: ValueKey('limit-$m'),
                      label: Text(
                        m == 0 ? 'No limit' : '$m min',
                        style: bolo(14, color: m == settings.playLimitMinutes ? Colors.white : BoloColors.ink),
                      ),
                      selected: m == settings.playLimitMinutes,
                      selectedColor: BoloColors.ink,
                      showCheckmark: false,
                      onSelected: (_) => context.read<SettingsCubit>().setPlayLimit(m),
                    ),
                ],
              ),
            ],
          ),
          _Card(
            children: [
              _label('Fun test: would parents pay?'),
              const SizedBox(height: 6),
              Text('Yes ${survey['Yes']} · Maybe ${survey['Maybe']} · No ${survey['No']}', style: bolo(16)),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB0302E),
              side: const BorderSide(color: Color(0xFFC2413F), width: 2),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Reset all progress?'),
                  content: const Text('This clears levels, stickers and the weekly report on this device.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true && context.mounted) await context.read<ProgressCubit>().reset();
            },
            child: Text('Reset all progress…', style: bolo(16, color: const Color(0xFFB0302E))),
          ),
        ],
      ),
    );
  }

  static Widget _label(String text) => Text(
    text.toUpperCase(),
    style: bolo(12, weight: FontWeight.w900, color: BoloColors.inkSoft).copyWith(letterSpacing: .6),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: BoloColors.inkLine, offset: Offset(0, 1))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}
