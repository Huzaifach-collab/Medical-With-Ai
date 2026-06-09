// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

class WebNotificationHelper {
  WebNotificationHelper._();

  static Future<void> requestPermission() async {
    if (!html.Notification.supported) return;
    if (html.Notification.permission != 'granted') {
      await html.Notification.requestPermission();
    }
  }

  static void showNotification({
    required String title,
    required String body,
  }) {
    if (!html.Notification.supported) return;
    if (html.Notification.permission == 'granted') {
      html.Notification(title, body: body);
    }
  }
}
