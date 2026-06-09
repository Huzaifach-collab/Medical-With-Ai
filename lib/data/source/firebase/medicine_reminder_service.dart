import 'package:cloud_firestore/cloud_firestore.dart';
import '../../model/medicine_reminder_model.dart';

class MedicineReminderService {
  MedicineReminderService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference<Map<String, dynamic>> _collection =
      _firestore.collection('medicine_reminders');

  static Future<void> addMedicine({
    required String userId,
    required String medicineName,
    required String note,
    required int hour,
    required int minute,
  }) async {
    final model = MedicineReminderModel(
      id: '',
      userId: userId,
      medicineName: medicineName,
      note: note,
      hour: hour,
      minute: minute,
      isEnabled: true,
      lastTriggeredKey: '',
      createdAt: Timestamp.now(),
    );

    await _collection.add(model.toMap());
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMedicines(
      String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        //.orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Future<void> deleteMedicine(String docId) async {
    await _collection.doc(docId).delete();
  }

  static Future<void> toggleMedicine({
    required String docId,
    required bool value,
  }) async {
    await _collection.doc(docId).update({
      'isEnabled': value,
    });
  }

  static Future<void> updateLastTriggeredKey({
    required String docId,
    required String key,
  }) async {
    await _collection.doc(docId).update({
      'lastTriggeredKey': key,
    });
  }
}
