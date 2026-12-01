
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Stream<List<Clothing>> getClothing() {
    return _firestore
        .collection('clothing')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return Clothing.fromFirestore(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }

  Future<Clothing?> getClothingById(String id) async {
    final document = await _firestore
        .collection('clothing')
        .doc(id)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return Clothing.fromFirestore(
      document.id,
      document.data()!,
    );
  }
}
