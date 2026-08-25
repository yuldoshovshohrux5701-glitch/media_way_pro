import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Foydalanuvchi ma'lumotlarini saqlash
  Future<void> updateProfile(String name, String role) async {
    try {
      await _db.collection('users').doc('user_1').set({
        'name': name,
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Xatolik yuz berdi: $e');
      rethrow;
    }
  }

  // Foydalanuvchi ma'lumotlarini olish (Stream orqali doimiy yangilanib turadi)
  Stream<DocumentSnapshot> getProfileStream() {
    return _db.collection('users').doc('user_1').snapshots();
  }
}
