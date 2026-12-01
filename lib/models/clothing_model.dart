
class Clothing {
  final String id;
  final String title;
  final String size;
  final double price;
  final String imageUrl;
  final String description;
  final String category;
  final int stock;

  const Clothing({
    required this.id,
    required this.title,
    required this.size,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.category,
    required this.stock,
  });

  factory Clothing.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return Clothing(
      id: id,
      title: data['title'] as String? ?? '',
      size: data['size'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'size': size,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'category': category,
      'stock': stock,
    };
  }
}
