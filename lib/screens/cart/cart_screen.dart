
import 'package:flutter/material.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 65,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Your Cart',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your shopping cart is currently empty.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
