import 'package:flutter/widgets.dart';

import 'notification_service.dart';
import 'purchase_service.dart';
import 'settings_controller.dart';
import 'storage_service.dart';

/// Simple container for app-wide services.
class AppServices {
  const AppServices({
    required this.storage,
    required this.settings,
    required this.purchases,
    required this.notifications,
  });

  final StorageService storage;
  final SettingsController settings;
  final PurchaseService purchases;
  final NotificationService notifications;
}

/// Makes [AppServices] available to every screen.
class ServiceScope extends InheritedWidget {
  const ServiceScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ServiceScope>();
    assert(scope != null, 'ServiceScope not found in widget tree');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(ServiceScope oldWidget) =>
      services != oldWidget.services;
}
