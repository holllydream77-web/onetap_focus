import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/sounds.dart';
import 'audio_service.dart';

enum TimerStatus { idle, running, paused }

/// Focus timer. Starting/pausing the timer also starts/pauses the sound.
class TimerController extends ChangeNotifier {
  TimerController({
    required this._audio,
    required int initialMinutes,
    required FocusSound initialSound,
    required this.onCompleted,
  }) : _minutes = initialMinutes,
       _sound = initialSound,
       _remaining = Duration(minutes: initialMinutes);

  final AudioService _audio;

  /// Called with the session length when a session finishes.
  final void Function(int minutes) onCompleted;

  int _minutes;
  FocusSound _sound;
  TimerStatus _status = TimerStatus.idle;
  Duration _remaining;
  DateTime? _endAt;
  Timer? _ticker;

  int get minutes => _minutes;
  FocusSound get sound => _sound;
  TimerStatus get status => _status;
  Duration get remaining => _remaining;
  bool get isRunning => _status == TimerStatus.running;

  double get progress {
    final total = Duration(minutes: _minutes).inMilliseconds;
    if (total == 0) return 0;
    return (1 - _remaining.inMilliseconds / total).clamp(0.0, 1.0);
  }

  void selectPreset(int minutes) {
    _cancelTicker();
    unawaited(_audio.stop());
    _minutes = minutes;
    _remaining = Duration(minutes: minutes);
    _status = TimerStatus.idle;
    notifyListeners();
  }

  void selectSound(FocusSound sound) {
    if (_sound == sound) return;
    _sound = sound;
    if (isRunning) {
      unawaited(_audio.play(sound));
    } else {
      unawaited(_audio.stop());
    }
    notifyListeners();
  }

  void toggle() => isRunning ? pause() : start();

  void start() {
    if (isRunning) return;
    _endAt = DateTime.now().add(_remaining);
    _status = TimerStatus.running;
    _ticker = Timer.periodic(const Duration(milliseconds: 250), _tick);
    unawaited(_audio.play(_sound));
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    _remaining = _endAt!.difference(DateTime.now());
    _cancelTicker();
    _status = TimerStatus.paused;
    unawaited(_audio.pause());
    notifyListeners();
  }

  void reset() => selectPreset(_minutes);

  void _tick(Timer _) => refresh();

  /// Recomputes the remaining time from the stored end time. Called on every
  /// tick and when the app returns to the foreground, so the countdown stays
  /// correct even if timers were throttled while in the background.
  void refresh() {
    if (!isRunning || _endAt == null) return;
    final left = _endAt!.difference(DateTime.now());
    if (left <= Duration.zero) {
      _complete();
    } else {
      _remaining = left;
      notifyListeners();
    }
  }

  void _complete() {
    _cancelTicker();
    unawaited(_audio.stop());
    final finished = _minutes;
    _status = TimerStatus.idle;
    _remaining = Duration(minutes: _minutes);
    HapticFeedback.heavyImpact();
    notifyListeners();
    onCompleted(finished);
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _cancelTicker();
    unawaited(_audio.dispose());
    super.dispose();
  }
}
