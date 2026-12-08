import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/constants.dart';
import 'storage_service.dart';

enum SubscriptionPlan { monthly, annual }

enum PurchaseResult { success, cancelled, notConfigured, nothingToRestore, error }

/// Subscription service backed by RevenueCat (purchases_flutter).
///
/// Keys / entitlement id live in [RevenueCatConfig] (lib/config/constants.dart).
/// If the platform API key is empty, RevenueCat is never configured and the app
/// simply stays Free: nothing here throws. All SDK calls are wrapped in
/// try/catch and reported through [PurchaseResult].
class PurchaseService extends ChangeNotifier {
  PurchaseService(this._storage);

  final StorageService _storage;

  /// Real entitlement state (cached locally so the app works offline).
  bool _entitled = false;

  /// Debug-only in-memory override (never persisted). See [debugSetPro].
  bool? _debugOverride;

  bool _sdkReady = false;
  String? _monthlyPrice;
  String? _annualPrice;

  /// True when the user has an active entitlement (or the debug override).
  bool get isPro => _debugOverride ?? _entitled;

  String get monthlyPrice =>
      _monthlyPrice ?? RevenueCatConfig.fallbackMonthlyPrice;
  String get annualPrice =>
      _annualPrice ?? RevenueCatConfig.fallbackAnnualPrice;

  /// Debug builds only: force Pro on/off in memory (resets on app restart).
  void debugSetPro(bool value) {
    if (!kDebugMode) return;
    _debugOverride = value;
    notifyListeners();
  }

  /// Called from main() (existing call). Fast: only configures the SDK, the
  /// network refresh runs in the background so app start-up is not delayed.
  Future<void> init() async {
    _entitled = _storage.isPro;
    if (!RevenueCatConfig.isConfigured) {
      debugPrint('PurchaseService: RevenueCat key empty -> staying Free.');
      return;
    }
    try {
      await Purchases.configure(PurchasesConfiguration(RevenueCatConfig.apiKey));
      _sdkReady = true;
      Purchases.addCustomerInfoUpdateListener(_applyCustomerInfo);
      unawaited(_refresh());
    } catch (e) {
      debugPrint('PurchaseService: configure failed: $e');
    }
  }

  Future<void> _refresh() async {
    try {
      _applyCustomerInfo(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('PurchaseService: getCustomerInfo failed: $e');
    }
    try {
      final offering = (await Purchases.getOfferings()).current;
      _monthlyPrice = offering?.monthly?.storeProduct.priceString;
      _annualPrice = offering?.annual?.storeProduct.priceString;
      notifyListeners();
    } catch (e) {
      debugPrint('PurchaseService: getOfferings failed: $e');
    }
  }

  void _applyCustomerInfo(CustomerInfo info) {
    final active =
        info.entitlements.active.containsKey(RevenueCatConfig.entitlementId);
    if (active != _entitled) {
      _entitled = active;
      unawaited(_storage.setPro(active));
    }
    notifyListeners();
  }

  Future<PurchaseResult> purchase(SubscriptionPlan plan) async {
    if (!RevenueCatConfig.isConfigured || !_sdkReady) {
      return PurchaseResult.notConfigured;
    }
    try {
      final offering = (await Purchases.getOfferings()).current;
      final package = plan == SubscriptionPlan.monthly
          ? offering?.monthly
          : offering?.annual;
      if (package == null) return PurchaseResult.error;
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _applyCustomerInfo(result.customerInfo);
      return _entitled ? PurchaseResult.success : PurchaseResult.error;
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseResult.cancelled;
      }
      debugPrint('PurchaseService: purchase failed: $e');
      return PurchaseResult.error;
    } catch (e) {
      debugPrint('PurchaseService: purchase failed: $e');
      return PurchaseResult.error;
    }
  }

  Future<PurchaseResult> restore() async {
    if (!RevenueCatConfig.isConfigured || !_sdkReady) {
      return PurchaseResult.notConfigured;
    }
    try {
      _applyCustomerInfo(await Purchases.restorePurchases());
      return _entitled
          ? PurchaseResult.success
          : PurchaseResult.nothingToRestore;
    } on PlatformException catch (e) {
      debugPrint('PurchaseService: restore failed: $e');
      return PurchaseResult.error;
    } catch (e) {
      debugPrint('PurchaseService: restore failed: $e');
      return PurchaseResult.error;
    }
  }
}
