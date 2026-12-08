import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../config/constants.dart';
import '../config/sounds.dart';
import '../l10n/app_localizations.dart';
import '../models/focus_session.dart';
import '../services/app_services.dart';
import '../services/audio_service.dart';
import '../services/timer_controller.dart';
import '../widgets/ad_banner_slot.dart';
import '../widgets/circular_timer.dart';
import '../widgets/sound_chips.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

/// Screen 1: main timer.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen>
    with WidgetsBindingObserver {
  TimerController? _timer;
  late AppServices _services;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _timer?.refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServiceScope.of(context);
    _timer ??= TimerController(
      audio: AudioService(),
      initialMinutes:
          AppConstants.presetMinutes.contains(
            _services.storage.lastPresetMinutes,
          )
          ? _services.storage.lastPresetMinutes
          : AppConstants.defaultPresetMinutes,
      initialSound: _initialSound(),
      onCompleted: _onCompleted,
    );
  }

  FocusSound _initialSound() {
    final sound = FocusSound.fromId(_services.storage.lastSoundId);
    if (sound.isPremium && !_services.purchases.isPro) {
      return FocusSound.brownNoise;
    }
    return sound;
  }

  Future<void> _onCompleted(int minutes) async {
    await _services.storage.addSession(
      FocusSession(completedAt: DateTime.now(), minutes: minutes),
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await _services.notifications.showFocusComplete(
      title: l10n.notificationTitle,
      body: l10n.notificationBody(minutes),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.notificationTitle)));
  }

  void _openPaywall() {
    _timer?.pause();
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  void _openStats() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const StatsScreen()));
  }

  void _onStartPause() {
    final timer = _timer!;
    // Ask for notification permission on the first Start tap, without
    // blocking the timer on the user's answer.
    if (!timer.isRunning) {
      unawaited(_services.notifications.requestPermissionIfNeeded());
    }
    timer.toggle();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.dispose();
    super.dispose();
  }

  String _caption(AppLocalizations l10n, TimerStatus status) =>
      switch (status) {
        TimerStatus.idle => l10n.statusReady,
        TimerStatus.running => l10n.statusFocusing,
        TimerStatus.paused => l10n.statusPaused,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timer = _timer!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.statsTitle,
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: _openStats,
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openPaywall,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([timer, _services.purchases]),
          builder: (context, _) {
            final isPro = _services.purchases.isPro;
            return Column(
              children: [
                // Top: one-tap presets.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      for (final m in AppConstants.presetMinutes)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _PresetButton(
                              label: l10n.minutesShort(m),
                              selected: timer.minutes == m,
                              onTap: () {
                                timer.selectPreset(m);
                                _services.storage.setLastPresetMinutes(m);
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Center: timer + big start/pause button.
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularTimer(
                            progress: timer.progress,
                            remaining: timer.remaining,
                            caption: _caption(l10n, timer.status),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: 200,
                            height: 64,
                            child: FilledButton.icon(
                              onPressed: _onStartPause,
                              icon: Icon(
                                timer.isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 32,
                              ),
                              label: Text(
                                timer.isRunning ? l10n.pause : l10n.start,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 48,
                            child: timer.status == TimerStatus.paused
                                ? TextButton(
                                    onPressed: timer.reset,
                                    child: Text(l10n.reset),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bottom: sound chips.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SoundChips(
                    selected: timer.sound,
                    isPro: isPro,
                    onSelected: (s) {
                      timer.selectSound(s);
                      _services.storage.setLastSoundId(s.id);
                    },
                    onLockedTap: _openPaywall,
                  ),
                ),
                // Very bottom: fixed AdMob banner area.
                AdBannerSlot(hidden: isPro),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Keep "15 min" etc. on one line even on narrow screens / large fonts.
    const style = ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
    );
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, maxLines: 1, softWrap: false),
    );
    return selected
        ? FilledButton.tonal(onPressed: onTap, style: style, child: text)
        : OutlinedButton(onPressed: onTap, style: style, child: text);
  }
}
