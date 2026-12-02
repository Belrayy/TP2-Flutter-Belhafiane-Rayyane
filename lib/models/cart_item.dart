class CartItem {
  final String id;
  final String title;
  final String size;
  final double price;
  final String imageUrl;
  final int quantity;

  const CartItem({
    required this.id,
    required this.title,
    required this.size,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  factory CartItem.fromFirestore(String id, Map<String, dynamic> data) {
    return CartItem(
      id: id,
      title: data['title'] as String? ?? '',
      size: data['size'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      imageUrl: (data['imageUrl'] ?? data['imageurl']) as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
