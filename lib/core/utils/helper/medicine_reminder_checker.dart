import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'web_notification_helper.dart';

class MedicineReminderChecker {
  MedicineReminderChecker._();

  static Timer? _timer;

  static void start({required String userId}) {
    stop();

    WebNotificationHelper.requestPermission();

    _timer = Timer.periodic(const Duration(seconds: 30), (_) async {
      final now = DateTime.now();

      final snapshot = await FirebaseFirestore.instance
          .collection('medicine_reminders')
          .where('userId', isEqualTo: userId)
          .where('isEnabled', isEqualTo: true)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final int hour = (data['hour'] ?? -1) as int;
        final int minute = (data['minute'] ?? -1) as int;
        final String medicineName = (data['medicineName'] ?? '').toString();
        final String note = (data['note'] ?? '').toString();
        final String lastTriggeredKey =
            (data['lastTriggeredKey'] ?? '').toString();

        final String currentKey =
            '${now.year}-${now.month}-${now.day}-$hour-$minute';

        if (now.hour == hour &&
            now.minute == minute &&
            lastTriggeredKey != currentKey) {
          WebNotificationHelper.showNotification(
            title: 'Medicine Reminder',
            body: note.isEmpty
                ? 'Time to take $medicineName'
                : '$medicineName - $note',
          );

          await doc.reference.update({
            'lastTriggeredKey': currentKey,
          });
        }
      }
    });
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
