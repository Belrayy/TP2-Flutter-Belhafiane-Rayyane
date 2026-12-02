
class Clothing {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;
  final String description;
  final int stock;

  Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.stock,
  });

  factory Clothing.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return Clothing(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      size: data['size'] ?? '',
      brand: data['brand'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      imageUrl: (data['imageUrl'] ?? data['imageurl']) as String? ?? '',
      description: data['description'] ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
    );
  }
}
