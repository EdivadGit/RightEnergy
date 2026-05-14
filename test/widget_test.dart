import 'package:flutter_test/flutter_test.dart';

import 'package:ems_cer/database/database_helper.dart';
import 'package:ems_cer/main.dart';
import 'package:ems_cer/services/appliance_repository.dart';
import 'package:ems_cer/services/locale_controller.dart';
import 'package:ems_cer/services/location_service.dart';
import 'package:ems_cer/services/notification_scheduler.dart';
import 'package:ems_cer/services/notification_service.dart';
import 'package:ems_cer/services/notifications_controller.dart';
import 'package:ems_cer/services/theme_controller.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    const notifications = NoopNotificationService();
    final app = EmsApp(
      theme: ThemeController(),
      locale: LocaleController(),
      appliances: ApplianceRepository(DatabaseHelper.instance),
      notifications: notifications,
      notificationsEnabled: NotificationsController(),
      notificationScheduler: NotificationScheduler(notifications),
      location: LocationService.instance,
    );
    await tester.pumpWidget(app);
  });
}
