import 'dart:io' show Platform;

/// General app constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'OneTap Focus';

  /// One-tap timer presets (minutes).
  static const List<int> presetMinutes = [15, 25, 45, 60];
  static const int defaultPresetMinutes = 25;

  /// Supported UI languages. English is the default.
  static const List<String> supportedLanguageCodes = ['en', 'ja', 'ko'];
  static const String defaultLanguageCode = 'en';

  /// Max number of completed sessions kept in local storage.
  static const int maxStoredSessions = 2000;
}

/// Google AdMob configuration.
///
/// TODO(ads): Replace the Google official TEST ids below with your real
/// AdMob ad unit ids before release. Also replace the AdMob APP ids in
/// android/app/src/main/AndroidManifest.xml and ios/Runner/Info.plist.
class AdConfig {
  AdConfig._();

  /// Set to false to hide ads entirely (only the reserved space placeholder).
  static const bool adsEnabled = true;

  // Google official test banner ids (safe to use during development).
  static const String androidBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // TODO(ads): real id
  static const String iosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716'; // TODO(ads): real id

  static String get bannerAdUnitId =>
      Platform.isIOS ? iosBannerAdUnitId : androidBannerAdUnitId;

  /// Height of the fixed area reserved for the banner at the bottom.
  static const double bannerHeight = 60;
}

/// RevenueCat configuration.
///
/// TODO(revenuecat): Put your real RevenueCat public SDK keys, entitlement
/// and product ids here, then implement the SDK calls in
/// lib/services/purchase_service.dart.
class RevenueCatConfig {
  RevenueCatConfig._();

  // TODO(revenuecat): paste your public SDK keys. Empty = RevenueCat is not
  // configured and the app stays Free (no crash).
  static const String androidApiKey = '';
  static const String iosApiKey = '';

  static const String entitlementId = 'pro';
  static const String monthlyProductId = 'onetap_focus_pro_monthly';
  static const String annualProductId = 'onetap_focus_pro_annual';

  /// Display prices used until real prices come from RevenueCat offerings.
  static const String fallbackMonthlyPrice = '\$2.99'; // TODO(revenuecat)
  static const String fallbackAnnualPrice = '\$19.99'; // TODO(revenuecat)

  static String get apiKey => Platform.isIOS ? iosApiKey : androidApiKey;

  static bool get isConfigured => apiKey.trim().isNotEmpty;
}

/// Legal links shown on the paywall (required by store review).
///
/// TODO(legal): replace the placeholder URLs with your real pages.
class LegalLinks {
  LegalLinks._();

  static const String privacyPolicyUrl = 'https://example.com/onetap-focus/privacy';
  static const String termsOfUseUrl = 'https://example.com/onetap-focus/terms';
}

/// Background audio (media notification) configuration.
class AudioConfig {
  AudioConfig._();

  static const String notificationChannelId =
      'com.onetapfocus.onetap_focus.audio';
  static const String notificationChannelName = 'Focus sound';
}

/// Local notification configuration.
class NotificationConfig {
  NotificationConfig._();

  static const String channelId = 'focus_complete';
  static const String channelName = 'Focus complete';
  static const String channelDescription =
      'Notifies you when a focus session ends.';
  static const int focusCompleteId = 1;
}

/// Keys used in shared_preferences.
class StorageKeys {
  StorageKeys._();

  static const String languageCode = 'language_code';
  static const String sessions = 'focus_sessions';
  static const String isPro = 'is_pro';
  static const String lastPresetMinutes = 'last_preset_minutes';
  static const String lastSoundId = 'last_sound_id';
}
