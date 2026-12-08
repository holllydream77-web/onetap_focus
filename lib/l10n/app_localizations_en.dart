// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OneTap Focus';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reset';

  @override
  String get statusReady => 'Ready to focus';

  @override
  String get statusFocusing => 'Focusing';

  @override
  String get statusPaused => 'Paused';

  @override
  String get soundBrownNoise => 'Brown Noise';

  @override
  String get soundRain => 'Rain';

  @override
  String get soundFireplace => 'Fireplace';

  @override
  String get soundCafe => 'Cafe';

  @override
  String get soundWaves => 'Waves';

  @override
  String get soundForest => 'Forest';

  @override
  String get soundPinkNoise => 'Pink Noise';

  @override
  String get soundWhiteNoise => 'White Noise';

  @override
  String get statsTitle => 'Focus Stats';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get todayFocus => 'Today\'s focus';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions yet',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Last 7 days';

  @override
  String weekTotal(int minutes) {
    return 'Total $minutes min';
  }

  @override
  String get language => 'Language';

  @override
  String get proTitle => 'OneTap Focus Pro';

  @override
  String get proDescription => 'Unlock all sounds and remove ads.';

  @override
  String get proActive => 'Pro is active';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planAnnual => 'Annual';

  @override
  String pricePerMonth(String price) {
    return '$price / month';
  }

  @override
  String pricePerYear(String price) {
    return '$price / year';
  }

  @override
  String get bestValue => 'Best value';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get restoreNothing => 'No purchases to restore.';

  @override
  String get purchaseSuccess => 'Thank you! Pro is now active.';

  @override
  String get purchaseCancelled => 'Purchase cancelled.';

  @override
  String get purchaseNotConfigured => 'Purchases are not available yet.';

  @override
  String get purchaseError => 'Something went wrong. Please try again.';

  @override
  String get notificationTitle => 'Focus session complete';

  @override
  String notificationBody(int minutes) {
    return 'Great job! You focused for $minutes minutes.';
  }

  @override
  String get adPlaceholder => 'Ad';

  @override
  String get autoRenewNotice =>
      'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. You can manage or cancel anytime in your store account settings.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link.';
}
