// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'OneTap Focus';

  @override
  String minutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String get start => 'スタート';

  @override
  String get pause => '一時停止';

  @override
  String get reset => 'リセット';

  @override
  String get statusReady => '集中する準備OK';

  @override
  String get statusFocusing => '集中中';

  @override
  String get statusPaused => '一時停止中';

  @override
  String get soundBrownNoise => 'ブラウンノイズ';

  @override
  String get soundRain => '雨';

  @override
  String get soundFireplace => '暖炉';

  @override
  String get soundCafe => 'カフェ';

  @override
  String get soundWaves => '波';

  @override
  String get soundForest => '森';

  @override
  String get soundPinkNoise => 'ピンクノイズ';

  @override
  String get soundWhiteNoise => 'ホワイトノイズ';

  @override
  String get statsTitle => '集中の記録';

  @override
  String get settingsTitle => '設定';

  @override
  String get todayFocus => '今日の集中時間';

  @override
  String minutesValue(int minutes) {
    return '$minutes分';
  }

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセッション',
      zero: 'まだセッションがありません',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '過去7日間';

  @override
  String weekTotal(int minutes) {
    return '合計 $minutes分';
  }

  @override
  String get language => '言語';

  @override
  String get proTitle => 'OneTap Focus Pro';

  @override
  String get proDescription => 'すべてのサウンドを解放し、広告を非表示にします。';

  @override
  String get proActive => 'Pro が有効です';

  @override
  String get planMonthly => '月額プラン';

  @override
  String get planAnnual => '年額プラン';

  @override
  String pricePerMonth(String price) {
    return '$price / 月';
  }

  @override
  String pricePerYear(String price) {
    return '$price / 年';
  }

  @override
  String get bestValue => 'お得';

  @override
  String get subscribe => '購読する';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get restoreNothing => '復元できる購入はありません。';

  @override
  String get purchaseSuccess => 'ありがとうございます！Pro が有効になりました。';

  @override
  String get purchaseCancelled => '購入をキャンセルしました。';

  @override
  String get purchaseNotConfigured => '現在、購入はご利用いただけません。';

  @override
  String get purchaseError => 'エラーが発生しました。もう一度お試しください。';

  @override
  String get notificationTitle => '集中セッション完了';

  @override
  String notificationBody(int minutes) {
    return 'お疲れさまでした！$minutes分集中しました。';
  }

  @override
  String get adPlaceholder => '広告';

  @override
  String get autoRenewNotice =>
      'サブスクリプションは、現在の期間が終了する24時間前までに解約しない限り自動的に更新されます。ストアのアカウント設定でいつでも管理・解約できます。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get linkOpenFailed => 'リンクを開けませんでした。';
}
