import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String role;
  final int coins;
  final String profileImage;
  final double studyTime;
  final int rank;
  final int certificates;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    this.coins = 0,
    this.profileImage = '',
    this.studyTime = 0.0,
    this.rank = 0,
    this.certificates = 0,
  });

  // Bazadan kelgan ma'lumotni modelga o'tkazish
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      role: data['role'] ?? '',
      coins: data['coins'] ?? 0,
      profileImage: data['profileImage'] ?? '',
      studyTime: (data['studyTime'] ?? 0.0).toDouble(),
      rank: data['rank'] ?? 0,
      certificates: data['certificates'] ?? 0,
    );
  }

  // Modelni bazaga yozish uchun Map-ga o'tkazish
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'coins': coins,
      'profileImage': profileImage,
      'studyTime': studyTime,
      'rank': rank,
      'certificates': certificates,
    };
  }
}
