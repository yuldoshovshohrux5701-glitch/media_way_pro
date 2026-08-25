import 'package:flutter/material.dart';
import 'package:untitled/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? get user => _user;

  void listenToUser(String userId) {
    _db.collection('users').doc(userId).snapshots().listen((doc) {
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
        notifyListeners();
      }
    });
  }

  // Raqam bazada bor-yo'qligini tekshirish
  Future<bool> checkUserByPhone(String phoneNumber) async {
    final result = await _db
        .collection('users')
        .where('phone', isEqualTo: phoneNumber)
        .get();
    return result.docs.isNotEmpty;
  }

  // Yangi foydalanuvchi yaratish
  Future<void> createUser({
    required String uid,
    required String name,
    required String phone,
    required String role,
    String? imageUrl,
  }) async {
    await _db.collection('users').doc(uid).set({
      'name': name,
      'phone': phone,
      'role': role,
      'coins': 100, // Bonus ro'yxatdan o'tgani uchun
      'studyTime': 0.0,
      'rank': 0,
      'certificates': 0,
      'profileImage': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Profilni yangilash
  Future<void> updateProfile(String name, String role) async {
    if (_user == null) return;
    await _db.collection('users').doc(_user!.id).update({
      'name': name,
      'role': role,
    });
  }

  // Foydalanuvchi ma'lumotlarini bazadan o'chirish
  Future<void> deleteUserData() async {
    if (_user == null) return;
    await _db.collection('users').doc(_user!.id).delete();
    _user = null;
    notifyListeners();
  }
}
