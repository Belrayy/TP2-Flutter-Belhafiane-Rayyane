
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item.dart';
import '../models/clothing_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<CartItem>> getCartItems() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.error(StateError('Utilisateur non connecté'));
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => CartItem.fromFirestore(
                    document.id,
                    document.data(),
                  ))
              .toList(),
        );
  }

  Future<void> removeFromCart(String itemId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecté');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(itemId)
        .delete();
  }

  Future<void> addToCart(Clothing clothing) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final cartRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(clothing.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(cartRef);

      if (snapshot.exists) {
        transaction.update(cartRef, {
          'quantity': FieldValue.increment(1),
        });
      } else {
        transaction.set(cartRef, {
          'clothingId': clothing.id,
          'title': clothing.title,
          'category': clothing.category,
          'size': clothing.size,
          'brand': clothing.brand,
          'price': clothing.price,
          'imageUrl': clothing.imageUrl,
          'quantity': 1,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}
