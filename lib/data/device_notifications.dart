import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../ui/look.dart';
import 'reminders.dart';

/// Notifications of an Android phone.
final class DeviceNotifications implements Notifications {
  DeviceNotifications({required this.onOpened});

  /// The user tapped a notification.
  final VoidCallback onOpened;

  static const _mostPlanned = 14;

  final _plugin = FlutterLocalNotificationsPlugin();
  late final _ready = _start();
  Future<void> _last = Future.value();

  Future<void> _start() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (_) => onOpened(),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onOpened();
  }

  @override
  Future<bool> ask() async {
    await _ready;
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  /// One after the other, so an older plan never replaces a newer one.
  @override
  Future<void> replace(List<Reminder> reminders) =>
      _last = _last.then((_) => _replace(reminders)).catchError((Object error) {
        // A missing reminder must not stop the app.
        debugPrint('Reminders were not planned: $error');
      });

  Future<void> _replace(List<Reminder> reminders) async {
    await _ready;
    for (var id = 0; id < _mostPlanned; id++) {
      await _plugin.cancel(id: id);
    }
    for (final (id, reminder) in reminders.take(_mostPlanned).indexed) {
      // Folded, the notification is one short line with everything in it.
      // Opened, each fact has its own line.
      final lines = reminder.text.split('\n');
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: lines.join(' · '),
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        // A few minutes late is fine, and needs no special permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder',
            reminder.title,
            category: AndroidNotificationCategory.reminder,
            color: Look.gold,
            showWhen: false,
            styleInformation: lines.length > 1
                ? InboxStyleInformation(lines, contentTitle: reminder.title)
                : BigTextStyleInformation(reminder.text),
          ),
        ),
      );
    }
  }
}
