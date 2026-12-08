// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'OneTap Focus';

  @override
  String minutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String get start => '시작';

  @override
  String get pause => '일시정지';

  @override
  String get reset => '초기화';

  @override
  String get statusReady => '집중할 준비 완료';

  @override
  String get statusFocusing => '집중 중';

  @override
  String get statusPaused => '일시정지됨';

  @override
  String get soundBrownNoise => '브라운 노이즈';

  @override
  String get soundRain => '빗소리';

  @override
  String get soundFireplace => '모닥불';

  @override
  String get soundCafe => '카페';

  @override
  String get soundWaves => '파도';

  @override
  String get soundForest => '숲';

  @override
  String get soundPinkNoise => '핑크 노이즈';

  @override
  String get soundWhiteNoise => '화이트 노이즈';

  @override
  String get statsTitle => '집중 통계';

  @override
  String get settingsTitle => '설정';

  @override
  String get todayFocus => '오늘 집중 시간';

  @override
  String minutesValue(int minutes) {
    return '$minutes분';
  }

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count회 세션',
      zero: '아직 세션이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '최근 7일';

  @override
  String weekTotal(int minutes) {
    return '총 $minutes분';
  }

  @override
  String get language => '언어';

  @override
  String get proTitle => 'OneTap Focus Pro';

  @override
  String get proDescription => '모든 사운드를 열고 광고를 없애요.';

  @override
  String get proActive => 'Pro 이용 중';

  @override
  String get planMonthly => '월간 구독';

  @override
  String get planAnnual => '연간 구독';

  @override
  String pricePerMonth(String price) {
    return '$price / 월';
  }

  @override
  String pricePerYear(String price) {
    return '$price / 년';
  }

  @override
  String get bestValue => '추천';

  @override
  String get subscribe => '구독하기';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get restoreNothing => '복원할 구매 내역이 없어요.';

  @override
  String get purchaseSuccess => '감사합니다! Pro가 활성화됐어요.';

  @override
  String get purchaseCancelled => '구매가 취소됐어요.';

  @override
  String get purchaseNotConfigured => '아직 구매를 이용할 수 없어요.';

  @override
  String get purchaseError => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get notificationTitle => '집중 세션 완료';

  @override
  String notificationBody(int minutes) {
    return '수고했어요! $minutes분 동안 집중했어요.';
  }

  @override
  String get adPlaceholder => '광고';

  @override
  String get autoRenewNotice =>
      '구독은 현재 기간이 끝나기 24시간 전까지 취소하지 않으면 자동으로 갱신돼요. 스토어 계정 설정에서 언제든 관리하거나 해지할 수 있어요.';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get termsOfUse => '이용약관';

  @override
  String get linkOpenFailed => '링크를 열 수 없어요.';
}
