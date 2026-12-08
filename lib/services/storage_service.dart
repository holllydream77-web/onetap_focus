import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';
import '../models/focus_session.dart';

/// Local-only storage (shared_preferences). No server.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async =>
      StorageService(await SharedPreferences.getInstance());

  // ---- Settings ----
  String? get languageCode => _prefs.getString(StorageKeys.languageCode);
  Future<void> setLanguageCode(String code) =>
      _prefs.setString(StorageKeys.languageCode, code);

  bool get isPro => _prefs.getBool(StorageKeys.isPro) ?? false;
  Future<void> setPro(bool value) => _prefs.setBool(StorageKeys.isPro, value);

  int get lastPresetMinutes =>
      _prefs.getInt(StorageKeys.lastPresetMinutes) ??
      AppConstants.defaultPresetMinutes;
  Future<void> setLastPresetMinutes(int minutes) =>
      _prefs.setInt(StorageKeys.lastPresetMinutes, minutes);

  String? get lastSoundId => _prefs.getString(StorageKeys.lastSoundId);
  Future<void> setLastSoundId(String id) =>
      _prefs.setString(StorageKeys.lastSoundId, id);

  // ---- Focus sessions ----
  List<FocusSession> get sessions {
    final raw = _prefs.getStringList(StorageKeys.sessions) ?? const [];
    final result = <FocusSession>[];
    for (final item in raw) {
      try {
        final session = FocusSession.tryFromJson(
          jsonDecode(item) as Map<String, dynamic>,
        );
        if (session != null) result.add(session);
      } catch (_) {
        // Skip corrupted entries.
      }
    }
    return result;
  }

  Future<void> addSession(FocusSession session) async {
    final raw = [
      ...?_prefs.getStringList(StorageKeys.sessions),
      jsonEncode(session.toJson()),
    ];
    final trimmed = raw.length > AppConstants.maxStoredSessions
        ? raw.sublist(raw.length - AppConstants.maxStoredSessions)
        : raw;
    await _prefs.setStringList(StorageKeys.sessions, trimmed);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int minutesOn(DateTime day) => sessions
      .where((s) => _sameDay(s.completedAt, day))
      .fold(0, (sum, s) => sum + s.minutes);

  int sessionCountOn(DateTime day) =>
      sessions.where((s) => _sameDay(s.completedAt, day)).length;

  /// Minutes per day for the last [days] days, oldest first, today last.
  List<int> lastDaysMinutes(int days, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final all = sessions;
    return List.generate(days, (i) {
      final day = DateTime(today.year, today.month, today.day - (days - 1 - i));
      return all
          .where((s) => _sameDay(s.completedAt, day))
          .fold(0, (sum, s) => sum + s.minutes);
    });
  }
}
