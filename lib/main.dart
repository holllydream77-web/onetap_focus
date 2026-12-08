import 'package:flutter/widgets.dart';

import 'app.dart';
import 'services/ad_service.dart';
import 'services/app_services.dart';
import 'services/notification_service.dart';
import 'services/purchase_service.dart';
import 'services/settings_controller.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.create();
  final settings = SettingsController(storage);
  final purchases = PurchaseService(storage);
  final notifications = NotificationService();

  await purchases.init();
  await notifications.init();
  await AdService.init();

  runApp(
    OneTapFocusApp(
      services: AppServices(
        storage: storage,
        settings: settings,
        purchases: purchases,
        notifications: notifications,
      ),
    ),
  );
}
