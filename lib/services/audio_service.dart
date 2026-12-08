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
///
/// Sounds fade in/out (~0.28 s) when started, stopped, paused or switched.
/// Every public call bumps a generation counter and is queued, so operations
/// run one at a time; an older operation's fade aborts as soon as a newer call
/// arrives, and the newest call always ends at the user volume (never stuck
/// at 0).
class AudioService {
  static Future<void>? _backgroundInit;

  static const Duration _fadeStep = Duration(milliseconds: 20);
  static const int _fadeSteps = 14; // 14 * 20 ms = 280 ms for a full ramp

  AudioPlayer? _player;
  FocusSound? _loaded;

  /// Volume the user wants (1.0 = full; no volume setting exists yet).
  /// Fades always end here.
  final double _userVolume = 1.0;
  double _currentVolume = 1.0;

  int _generation = 0;
  bool _disposed = false;
  Future<void> _tail = Future<void>.value();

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
    return _player ??= AudioPlayer();
  }

  /// Runs [op] after all previously queued operations have finished.
  Future<void> _enqueue(Future<void> Function() op) {
    final next = _tail.then((_) => op()).catchError((Object e) {
      debugPrint('AudioService: operation failed: $e');
    });
    _tail = next;
    return next;
  }

  Future<void> _setVolume(AudioPlayer player, double volume) async {
    _currentVolume = volume;
    try {
      await player.setVolume(volume);
    } catch (e) {
      debugPrint('AudioService: setVolume failed: $e');
    }
  }

  /// Ramps the volume to [target]. Returns false if a newer call superseded
  /// this one (the newer call is then responsible for the final volume).
  Future<bool> _fadeTo(AudioPlayer player, double target, int gen) async {
    final from = _currentVolume;
    final distance = (target - from).abs();
    if (distance < 0.001) return gen == _generation;
    final steps = (_fadeSteps * distance / _userVolume).ceil().clamp(1, _fadeSteps);
    for (var i = 1; i <= steps; i++) {
      if (gen != _generation) return false;
      await _setVolume(player, from + (target - from) * i / steps);
      await Future<void>.delayed(_fadeStep);
    }
    return gen == _generation;
  }

  Future<void> play(FocusSound sound) {
    final gen = ++_generation;
    return _enqueue(() => _play(sound, gen));
  }

  Future<void> _play(FocusSound sound, int gen) async {
    if (gen != _generation || _disposed) return;
    final player = await _ensurePlayer();
    if (gen != _generation || _disposed) return;
    try {
      if (player.playing && _loaded == sound) {
        // Already playing this sound (e.g. a fade was interrupted): just
        // bring the volume back up.
        await _fadeTo(player, _userVolume, gen);
        return;
      }
      if (player.playing) {
        // Switching while playing: fade the old sound out first.
        if (!await _fadeTo(player, 0, gen)) return;
        await player.pause();
      }
      await _setVolume(player, 0);
      if (_loaded != sound) {
        _loaded = null;
        await player.setAudioSource(
          AudioSource.asset(
            sound.assetPath,
            tag: MediaItem(id: sound.id, title: AppConstants.appName),
          ),
        );
        await player.setLoopMode(LoopMode.one);
        _loaded = sound;
        if (gen != _generation || _disposed) return;
      }
      // play() completes only when playback stops, so don't await it.
      unawaited(
        player.play().catchError((Object e) {
          debugPrint('AudioService: play failed: $e');
        }),
      );
      await _fadeTo(player, _userVolume, gen);
    } catch (e) {
      _loaded = null;
      debugPrint(
        'AudioService: could not load ${sound.assetPath} '
        '(add the file to assets/sounds/). $e',
      );
    } finally {
      // Never leave the volume stuck low (also covers load failures).
      if (gen == _generation && !_disposed) {
        await _setVolume(player, _userVolume);
      }
    }
  }

  Future<void> pause() {
    final gen = ++_generation;
    return _enqueue(() => _halt(gen, stop: false));
  }

  Future<void> stop() {
    final gen = ++_generation;
    return _enqueue(() => _halt(gen, stop: true));
  }

  /// Fade out, then pause or stop, then restore the volume for next time.
  Future<void> _halt(int gen, {required bool stop}) async {
    final player = _player;
    if (player == null || _disposed) return;
    if (gen != _generation) return;
    try {
      if (player.playing && !await _fadeTo(player, 0, gen)) return;
      if (stop) {
        await player.stop();
        _loaded = null;
      } else {
        await player.pause();
      }
    } catch (e) {
      debugPrint('AudioService: ${stop ? 'stop' : 'pause'} failed: $e');
      if (stop) _loaded = null;
    } finally {
      if (gen == _generation && !_disposed) {
        await _setVolume(player, _userVolume);
      }
    }
  }

  Future<void> dispose() {
    _disposed = true;
    _generation++; // abort any running fade
    return _enqueue(() async => _player?.dispose());
  }
}
