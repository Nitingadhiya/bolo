import 'dart:math';

import 'package:bolo/app.dart';
import 'package:bolo/core/audio/sound_service.dart';
import 'package:bolo/core/audio/voice_service.dart';
import 'package:bolo/core/services.dart';
import 'package:bolo/core/storage/key_value_store.dart';
import 'package:bolo/features/progress/progress_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class Harness {
  Harness({MemoryStore? store, this.seed = 7}) : store = store ?? MemoryStore(), voice = FakeVoiceService(), sound = FakeSoundService();

  final MemoryStore store;
  final FakeVoiceService voice;
  final FakeSoundService sound;
  final int seed;
  late final BoloServices services = BoloServices(voice: voice, sound: sound, store: store);
  late final ProgressCubit progress = ProgressCubit(store, random: Random(seed));

  Future<void> pump(WidgetTester tester, {Widget? home}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BoloApp(services: services, progress: progress, home: home));
    await tester.pump();
  }
}

/// Pumps frames for [ms] milliseconds without waiting for endless animations.
Future<void> wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
