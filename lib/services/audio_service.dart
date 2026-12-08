import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../config/sounds.dart';

/// Audio abstraction so the player implementation can be swapped later.
/// Missing / invalid asset files are handled gracefully (timer keeps working).
class AudioService {
  final AudioPlayer _player = AudioPlayer();
  FocusSound? _loaded;

  Future<void> play(FocusSound sound) async {
    try {
      if (_loaded != sound) {
        await _player.setAsset(sound.assetPath);
        await _player.setLoopMode(LoopMode.one);
        _loaded = sound;
      }
      // play() completes only when playback stops, so don't await it.
      unawaited(
        _player.play().catchError((Object e) {
          debugPrint('AudioService: play failed: $e');
        }),
      );
    } catch (e) {
      _loaded = null;
      debugPrint(
        'AudioService: could not load ${sound.assetPath} '
        '(add the file to assets/sounds/). $e',
      );
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('AudioService: pause failed: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('AudioService: stop failed: $e');
    }
    _loaded = null;
  }

  Future<void> dispose() => _player.dispose();
}
