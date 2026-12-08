import 'package:flutter/widgets.dart';

import '../config/constants.dart';
import 'storage_service.dart';

/// Holds the selected UI language. Changes apply immediately and persist.
class SettingsController extends ChangeNotifier {
  SettingsController(this._storage)
    : _locale = Locale(
        AppConstants.supportedLanguageCodes.contains(_storage.languageCode)
            ? _storage.languageCode!
            : AppConstants.defaultLanguageCode,
      );

  final StorageService _storage;
  Locale _locale;

  Locale get locale => _locale;

  Future<void> setLanguage(String code) async {
    if (!AppConstants.supportedLanguageCodes.contains(code)) return;
    if (_locale.languageCode == code) return;
    _locale = Locale(code);
    notifyListeners();
    await _storage.setLanguageCode(code);
  }
}
