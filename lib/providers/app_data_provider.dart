import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:untitled/models/product_model.dart';
import 'package:untitled/models/reel_model.dart';

class AppDataProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<ProductModel> _products = [];
  List<ReelModel> _reels = [];
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  List<ReelModel> get reels => _reels;
  bool get isLoading => _isLoading;

  Future<void> fetchAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final productSnap = await _db.collection('product').get();
      _products = productSnap.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();

      final reelSnap = await _db.collection('reel').orderBy('createdAt', descending: true).get();
      _reels = reelSnap.docs
          .map((doc) => ReelModel.fromMap(doc.id, doc.data()))
          .toList();

    } catch (e) {
      print('Xatolik: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Yangi Reel qo'shish (Video faylni yuklash bilan)
  Future<void> addReelWithVideo({
    required File videoFile,
    required String description,
    required String tag,
    required String userName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      print("DEBUG: Video yuklash boshlandi...");
      // 1. Videoni Firebase Storage-ga yuklash
      String fileName = 'reels/${DateTime.now().millisecondsSinceEpoch}.mp4';
      Reference ref = _storage.ref().child(fileName);
      
      // Yuklash jarayonini kuzatish uchun
      UploadTask uploadTask = ref.putFile(videoFile);
      
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        print('DEBUG: Progress: ${(snapshot.bytesTransferred / snapshot.totalBytes) * 100} %');
      });

      TaskSnapshot snapshot = await uploadTask;
      String videoUrl = await snapshot.ref.getDownloadURL();
      print("DEBUG: Video yuklandi, URL: $videoUrl");

      // 2. Ma'lumotlarni Firestore-ga yozish
      await _db.collection('reel').add({
        'userName': userName,
        'userRole': 'Creator',
        'description': description,
        'tag': tag,
        'videoUrl': videoUrl,
        'likes': 0,
        'userImage': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print("DEBUG: Ma'lumotlar Firestore-ga yozildi.");

      await fetchAllData();
    } catch (e) {
      print('DEBUG: Video yuklashda xato: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
