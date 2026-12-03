import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class ClothingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const _maxEncodedImageBytes = 650 * 1024;

  Future<void> addClothing({
    required String ownerId,
    required String title,
    required String category,
    required String size,
    required String brand,
    required int price,
    required XFile image,
  }) async {
    final imageBytes = await _compressImage(await image.readAsBytes());
    final imageData = 'data:image/jpeg;base64,${base64Encode(imageBytes)}';

    await _firestore.collection('clothing').add({
      'title': title,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'imageUrl': imageData,
      'description': '',
      'stock': 1,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Uint8List> _compressImage(Uint8List originalBytes) async {
    final decoded = img.decodeImage(originalBytes);
    if (decoded == null) {
      throw const FormatException(
        'Le fichier sélectionné n’est pas une image valide.',
      );
    }

    const widths = [1200, 900, 700, 500, 350];
    const qualities = [80, 70, 60, 50, 40];
    for (final width in widths) {
      final resized = decoded.width > width
          ? img.copyResize(decoded, width: width)
          : decoded;
      for (final quality in qualities) {
        final encoded = img.encodeJpg(resized, quality: quality);
        if (encoded.length <= _maxEncodedImageBytes) {
          return Uint8List.fromList(encoded);
        }
      }
    }

    throw StateError(
      'L’image est trop volumineuse pour être enregistrée dans Firestore.',
    );
  }
}
