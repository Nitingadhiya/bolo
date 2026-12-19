import 'dart:math';

import 'package:bolo/app.dart';
import 'package:bolo/core/audio/sound_service.dart';
import 'package:bolo/core/audio/voice_service.dart';
import 'package:bolo/core/services.dart';
import 'package:bolo/core/storage/key_value_store.dart';
import 'package:bolo/features/daily/daily_cubit.dart';
import 'package:bolo/features/daily/play_timer.dart';
import 'package:bolo/features/progress/progress_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class Harness {
  /// [giftOpened] skips today's gift overlay so tests can reach Home.
  Harness({MemoryStore? store, this.seed = 7, bool giftOpened = true, DateTime Function()? clock})
    : store = store ?? MemoryStore(),
      voice = FakeVoiceService(),
      sound = FakeSoundService(),
      clock = clock ?? DateTime.now {
    if (giftOpened) this.store.values['daily.gift'] = dayKey(this.clock());
  }

  final MemoryStore store;
  final FakeVoiceService voice;
  final FakeSoundService sound;
  final int seed;
  final DateTime Function() clock;
  late final PlayTimer timer = PlayTimer(clock: clock);
  late final BoloServices services = BoloServices(voice: voice, sound: sound, store: store, timer: timer);
  late final ProgressCubit progress = ProgressCubit(store, random: Random(seed), clock: clock);
  late final DailyCubit daily = DailyCubit(store, clock: clock);

  Future<void> pump(WidgetTester tester, {Widget? home}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BoloApp(services: services, progress: progress, daily: daily, home: home));
    await tester.pump();
  }
}

/// Pumps frames for [ms] milliseconds without waiting for endless animations.
Future<void> wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
