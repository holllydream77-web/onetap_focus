import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../config/constants.dart';
import '../config/sounds.dart';

/// Audio abstraction so the player implementation can be swapped later.
/// Missing / invalid asset files are handled gracefully (timer keeps working).
///
/// Background playback uses just_audio_background (Android foreground media
/// service / iOS background audio). It is initialised lazily here, right before
/// the first player is created, so app start-up is not delayed.
class AudioService {
  static Future<void>? _backgroundInit;

  AudioPlayer? _player;
  FocusSound? _loaded;

  Future<AudioPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    try {
      _backgroundInit ??= JustAudioBackground.init(
        androidNotificationChannelId: AudioConfig.notificationChannelId,
        androidNotificationChannelName: AudioConfig.notificationChannelName,
        androidNotificationOngoing: true,
      );
      await _backgroundInit;
    } catch (e) {
      debugPrint('AudioService: background audio init failed: $e');
    }
    return _player = AudioPlayer();
  }

  Future<void> play(FocusSound sound) async {
    try {
      final player = await _ensurePlayer();
      if (_loaded != sound) {
        await player.setAudioSource(
          AudioSource.asset(
            sound.assetPath,
            tag: MediaItem(id: sound.id, title: AppConstants.appName),
          ),
        );
        await player.setLoopMode(LoopMode.one);
        _loaded = sound;
      }
      // play() completes only when playback stops, so don't await it.
      unawaited(
        player.play().catchError((Object e) {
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
      await _player?.pause();
    } catch (e) {
      debugPrint('AudioService: pause failed: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('AudioService: stop failed: $e');
    }
    _loaded = null;
  }

  Future<void> dispose() async => _player?.dispose();
}
