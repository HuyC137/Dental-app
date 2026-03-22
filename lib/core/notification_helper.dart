import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/intl.dart';

class NotificationHelper {
  static final _notification = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    // Icon mặc định (phải có file ic_launcher trong thư mục mipmap)
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notification.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        print("🔔 User bấm vào thông báo: ${details.payload}");
      },
    );
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required String appointmentTime,
  }) async {
    try {
      DateTime scheduledDate = DateFormat(
        "yyyy-MM-dd HH:mm",
      ).parse(appointmentTime);

      // Mặc định: Nhắc trước 1 tiếng
      DateTime reminderTime = scheduledDate.subtract(const Duration(hours: 1));

      // [DEMO] Để test ngay lập tức, hãy bỏ comment dòng dưới (Nhắc sau 10 giây)
      // reminderTime = DateTime.now().add(const Duration(seconds: 10));

      // Nếu giờ nhắc đã qua thì nhắc sau 1 phút
      if (reminderTime.isBefore(DateTime.now())) {
        reminderTime = DateTime.now().add(const Duration(minutes: 1));
      }

      await _notification.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(reminderTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'dental_channel_id',
            'Nhắc lịch khám',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),

        // CÚ PHÁP CHUẨN BẢN 17+
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print("✅ Đã hẹn thông báo lúc: $reminderTime");
    } catch (e) {
      print("❌ Lỗi hẹn giờ: $e");
    }
  }

  static Future<void> cancelNotification(int id) async {
    await _notification.cancel(id);
  }

  static Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'dental_channel_id',
            'Nhắc lịch khám',
            importance: Importance.max,
            priority: Priority.high,
          );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
      );

      await _notification.show(id, title, body, details);
      print("🔔 Đã gửi thông báo ngay lập tức: $title");
    } catch (e) {
      print("❌ Lỗi hiển thị thông báo: $e");
    }
  }
}
