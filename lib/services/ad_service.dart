import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/constants.dart';

/// AdMob setup. Ad unit ids live in lib/config/constants.dart (AdConfig).
class AdService {
  AdService._();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static Future<void> init() async {
    if (!AdConfig.adsEnabled) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (e) {
      debugPrint('AdService: init failed: $e');
    }
  }

  static BannerAd createBanner({
    required VoidCallback onLoaded,
    required VoidCallback onFailed,
  }) {
    return BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdService: banner failed: $error');
          ad.dispose();
          onFailed();
        },
      ),
    );
  }
}
