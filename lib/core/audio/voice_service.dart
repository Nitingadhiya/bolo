import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/language.dart';

/// Speaks to the child. Plays recorded native-speaker clips when every part
/// of a sentence has one; otherwise uses on-device text-to-speech. When the
/// phone has no voice for Gujarati or Hindi, it reads the Latin spelling with
/// an Indian English voice, so the child always hears something.
abstract class VoiceService {
  Future<void> init();
  Future<void> speak(List<Say> parts, AppLanguage language);
  Future<void> stop();
}

class TtsVoiceService implements VoiceService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _clipPlayer = AudioPlayer();
  final Map<String, bool> _hasVoice = {};
  Set<String> _clips = {};
  int _token = 0;

  @override
  Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _clips = manifest.listAssets().where((a) => a.startsWith('assets/voice/')).toSet();
    } catch (_) {
      _clips = {};
    }
    try {
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.15);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  Future<bool> _voiceFor(String locale) async {
    final cached = _hasVoice[locale];
    if (cached != null) return cached;
    bool ok;
    try {
      ok = (await _tts.isLanguageAvailable(locale)) == true;
    } catch (_) {
      ok = false;
    }
    return _hasVoice[locale] = ok;
  }

  String _clipPath(Say say, AppLanguage language) => 'assets/voice/${language.code}/${say.clip}.mp3';

  @override
  Future<void> speak(List<Say> parts, AppLanguage language) async {
    final token = ++_token;
    await stop();
    _token = token;
    if (parts.isEmpty) return;

    final allRecorded = parts.every((p) => p.clip != null && _clips.contains(_clipPath(p, language)));
    if (allRecorded) {
      for (final part in parts) {
        if (token != _token) return;
        final done = Completer<void>();
        final sub = _clipPlayer.onPlayerComplete.listen((_) => done.complete());
        try {
          await _clipPlayer.play(AssetSource(_clipPath(part, language).replaceFirst('assets/', '')));
          await done.future.timeout(const Duration(seconds: 6));
        } catch (_) {
          // fall through to the next part
        } finally {
          await sub.cancel();
        }
      }
      return;
    }

    try {
      if (await _voiceFor(language.ttsLocale)) {
        await _tts.setLanguage(language.ttsLocale);
        await _tts.speak(parts.map((p) => p.text).join(' '));
      } else {
        final fallback = await _voiceFor('en-IN') ? 'en-IN' : 'en-US';
        await _tts.setLanguage(fallback);
        await _tts.speak(parts.map((p) => p.latin).join(' '));
      }
    } catch (_) {
      // Speech is best effort: never crash a game over it.
    }
  }

  @override
  Future<void> stop() async {
    _token++;
    try {
      await _tts.stop();
      await _clipPlayer.stop();
    } catch (_) {}
  }
}

/// Records what was said; used in tests.
class FakeVoiceService implements VoiceService {
  final List<String> said = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> speak(List<Say> parts, AppLanguage language) async => said.add(parts.map((p) => p.text).join(' '));

  @override
  Future<void> stop() async {}
}
