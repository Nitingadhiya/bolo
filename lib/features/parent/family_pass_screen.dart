import 'package:flutter/material.dart';

import '../../core/painters/mithu_painter.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../games/game_registry.dart';

enum Plan { yearly, monthly, lifetime }

/// The Family Pass offer. In the PoC no payment is taken: the button asks the
/// parent whether they would pay, and the answer is kept on the device.
class FamilyPassScreen extends StatefulWidget {
  const FamilyPassScreen({super.key});

  @override
  State<FamilyPassScreen> createState() => _FamilyPassScreenState();
}

class _FamilyPassScreenState extends State<FamilyPassScreen> {
  Plan _plan = Plan.yearly;
  bool _asking = false;
  String? _answer;
  final GlobalKey _askKey = GlobalKey();

  void _ask() {
    setState(() => _asking = true);
    // Bring the question into view on small screens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _askKey.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 250), alignment: .5);
    });
  }

  static final _benefits = [
    'All 12 games ($lockedGameCount more to unlock)',
    'Gujarati, Hindi and English',
    'New festival pack every month',
    'Weekly progress report for you',
    'Record Nani or Dada saying the words',
    'No ads, ever. Works offline',
  ];

  String get _cta => switch (_plan) {
    Plan.yearly => 'Start 7-day free trial',
    Plan.monthly => 'Subscribe monthly',
    Plan.lifetime => 'Buy once, keep forever',
  };

  Future<void> _answerWith(String answer) async {
    await context.services.survey.add(answer);
    if (!mounted) return;
    setState(() {
      _asking = false;
      _answer = answer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BoloColors.rewardRoom,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: BoloColors.ink,
                    minimumSize: const Size(48, 48),
                  ),
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFFFFE9B8), borderRadius: BorderRadius.circular(99)),
                  child: Text('For grown-ups', style: bolo(13, color: const Color(0xFF6B5320))),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Mithu(mood: MithuMood.happy, size: 80),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bolo Family Pass', style: bolo(28, weight: FontWeight.w900, height: 1.1)),
                      Text(
                        'Help your child speak the family language',
                        style: bolo(15, weight: FontWeight.w700, color: const Color(0xFF6B5320)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  for (final b in _benefits)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check_rounded, color: BoloColors.greenDark),
                          const SizedBox(width: 10),
                          Expanded(child: Text(b, style: bolo(16))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final p in Plan.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        selected: p == _plan,
                        button: true,
                        child: GestureDetector(
                          onTap: () => setState(() => _plan = p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: p == _plan ? BoloColors.ink : const Color(0xFFF1E3C4), width: 3),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  p == Plan.yearly ? '7 DAYS FREE' : ' ',
                                  style: bolo(11, weight: FontWeight.w900, color: const Color(0xFF9A5B00)),
                                ),
                                Text(switch (p) {
                                  Plan.yearly => 'Yearly',
                                  Plan.monthly => 'Monthly',
                                  Plan.lifetime => 'Lifetime',
                                }, style: bolo(16, weight: FontWeight.w900)),
                                Text(
                                  'Price at launch',
                                  style: bolo(12, weight: FontWeight.w700, color: BoloColors.inkSoft),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (_answer != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFE8F7EC), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  'Thank you! Answer noted: $_answer. Ask the parent what price feels fair.',
                  textAlign: TextAlign.center,
                  style: bolo(16, color: const Color(0xFF1F6B35)),
                ),
              )
            else if (_asking)
              Container(
                key: _askKey,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: BoloColors.ink, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Test version: no payment is taken.',
                      style: bolo(15, weight: FontWeight.w700, color: const Color(0xFFDCE3EE)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Would you pay for this?',
                      style: bolo(18, weight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final a in ['Yes', 'Maybe', 'No'])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: a == 'Yes' ? BoloColors.yellow : const Color(0xFF34415F),
                                  foregroundColor: a == 'Yes' ? BoloColors.ink : Colors.white,
                                  minimumSize: const Size.fromHeight(46),
                                ),
                                onPressed: () => _answerWith(a),
                                child: Text(
                                  a,
                                  style: bolo(16, weight: FontWeight.w900, color: a == 'Yes' ? BoloColors.ink : Colors.white),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              )
            else
              FilledButton(
                key: const ValueKey('pass-cta'),
                style: FilledButton.styleFrom(
                  backgroundColor: BoloColors.ink,
                  minimumSize: const Size.fromHeight(60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _ask,
                child: Text(
                  _cta,
                  style: bolo(19, weight: FontWeight.w900, color: Colors.white),
                ),
              ),
            const SizedBox(height: 10),
            Text(
              'Prices set per country. Cancel anytime in Google Play.',
              textAlign: TextAlign.center,
              style: bolo(12, weight: FontWeight.w700, color: const Color(0xFF6B5320)),
            ),
          ],
        ),
      ),
    );
  }
}
