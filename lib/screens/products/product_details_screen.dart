
import 'package:flutter/material.dart';

import '../../models/clothing_model.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Clothing clothing;

  const ProductDetailsScreen({
    super.key,
    required this.clothing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: clothing.imageUrl.isEmpty
                  ? const Icon(
                      Icons.image_not_supported_outlined,
                      size: 70,
                    )
                  : Image.network(
                      clothing.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Icon(
                          Icons.broken_image_outlined,
                          size: 70,
                        );
                      },
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    '${clothing.price.toStringAsFixed(2)} MAD',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text('Taille : ${clothing.size}'),
                  const SizedBox(height: 12),

                  Text('Catégorie : ${clothing.category}'),
                  const SizedBox(height: 12),

                  Text('Stock : ${clothing.stock}'),
                  const SizedBox(height: 20),

                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(clothing.description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
