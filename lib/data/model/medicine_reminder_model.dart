import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineReminderModel {
  final String id;
  final String userId;
  final String medicineName;
  final String note;
  final int hour;
  final int minute;
  final bool isEnabled;
  final String lastTriggeredKey;
  final Timestamp createdAt;

  MedicineReminderModel({
    required this.id,
    required this.userId,
    required this.medicineName,
    required this.note,
    required this.hour,
    required this.minute,
    required this.isEnabled,
    required this.lastTriggeredKey,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'medicineName': medicineName,
      'note': note,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled,
      'lastTriggeredKey': lastTriggeredKey,
      'createdAt': createdAt,
    };
  }

  factory MedicineReminderModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return MedicineReminderModel(
      id: doc.id,
      userId: (data['userId'] ?? '').toString(),
      medicineName: (data['medicineName'] ?? '').toString(),
      note: (data['note'] ?? '').toString(),
      hour: (data['hour'] ?? 0) as int,
      minute: (data['minute'] ?? 0) as int,
      isEnabled: (data['isEnabled'] ?? true) as bool,
      lastTriggeredKey: (data['lastTriggeredKey'] ?? '').toString(),
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
    );
  }
}
