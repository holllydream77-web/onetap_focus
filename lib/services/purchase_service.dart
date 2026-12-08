import 'package:flutter/foundation.dart';

import '../config/constants.dart';
import 'storage_service.dart';

enum SubscriptionPlan { monthly, annual }

enum PurchaseResult { success, cancelled, notConfigured, nothingToRestore, error }

/// Subscription service (RevenueCat STUB).
///
/// TODO(revenuecat): Add `purchases_flutter` to pubspec.yaml and replace the
/// bodies below:
///   init()     -> Purchases.configure(PurchasesConfiguration(RevenueCatConfig.apiKey))
///                 then read customerInfo.entitlements.active[RevenueCatConfig.entitlementId]
///   purchase() -> Purchases.getOfferings() + Purchases.purchasePackage(...)
///   restore()  -> Purchases.restorePurchases()
/// The rest of the app only talks to this class, so nothing else must change.
class PurchaseService extends ChangeNotifier {
  PurchaseService(this._storage);

  final StorageService _storage;
  bool _isPro = false;

  /// True when the user has an active "pro" entitlement.
  bool get isPro => _isPro;

  String get monthlyPrice => RevenueCatConfig.fallbackMonthlyPrice;
  String get annualPrice => RevenueCatConfig.fallbackAnnualPrice;

  Future<void> init() async {
    // Cached entitlement so the app works offline.
    _isPro = _storage.isPro;
    if (!RevenueCatConfig.isConfigured) {
      debugPrint('PurchaseService: RevenueCat keys not set (stub mode).');
    }
  }

  Future<PurchaseResult> purchase(SubscriptionPlan plan) async {
    if (!RevenueCatConfig.isConfigured) return PurchaseResult.notConfigured;
    // TODO(revenuecat): real purchase flow.
    return PurchaseResult.notConfigured;
  }

  Future<PurchaseResult> restore() async {
    if (!RevenueCatConfig.isConfigured) return PurchaseResult.notConfigured;
    // TODO(revenuecat): real restore flow.
    return PurchaseResult.nothingToRestore;
  }

  // ignore: unused_element
  Future<void> _setPro(bool value) async {
    _isPro = value;
    await _storage.setPro(value);
    notifyListeners();
  }
}
