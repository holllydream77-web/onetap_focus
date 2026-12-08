import 'package:flutter_test/flutter_test.dart';
import 'package:onetap_focus/models/focus_session.dart';
import 'package:onetap_focus/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('StorageService aggregates focus minutes per day', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final now = DateTime(2026, 12, 8, 10);

    await storage.addSession(FocusSession(completedAt: now, minutes: 25));
    await storage.addSession(FocusSession(completedAt: now, minutes: 15));
    await storage.addSession(
      FocusSession(
        completedAt: now.subtract(const Duration(days: 1)),
        minutes: 45,
      ),
    );

    expect(storage.minutesOn(now), 40);
    expect(storage.sessionCountOn(now), 2);
    expect(storage.lastDaysMinutes(7, now: now), [0, 0, 0, 0, 0, 45, 40]);
  });
}
