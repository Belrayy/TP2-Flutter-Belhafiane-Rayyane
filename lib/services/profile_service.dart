import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();
    return document.data();
  }

  Future<void> saveProfile({
    required String uid,
    required String? birthday,
    required String address,
    required String postalCode,
    required String city,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    }, SetOptions(merge: true));
  }
}
