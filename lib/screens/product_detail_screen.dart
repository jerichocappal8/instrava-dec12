// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, String> product;

  const ProductDetailScreen({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = product['title'] ?? 'Product';
    final price = product['price'] ?? '';
    final image = product['image'] ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(title, style: const TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(image, height: 260, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Text(title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(price, style: const TextStyle(fontSize: 18, color: Colors.pink)),
          const SizedBox(height: 14),
          const Text("Product Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
            "This is a static demo product description. No database, "
            "no backend — everything is local.",
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),

          // Quantity selector (basic)
          Row(
            children: [
              const Text('Quantity:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              _QtySelector(),
            ],
          ),
          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                // When Add to Cart tapped, navigate to CartScreen with this item.
                // We'll pass quantity 1 by default.
                final cartItem = Map<String, dynamic>.from(product);
                cartItem['qty'] = '1';

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CartScreen(
                      items: [cartItem],
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
              ),
              child: const Text(
                "Add to Cart",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple local qty selector used only on this page (doesn't update product map here).
class _QtySelector extends StatefulWidget {
  @override
  State<_QtySelector> createState() => _QtySelectorState();
}

class _QtySelectorState extends State<_QtySelector> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _smallButton('-', () => setState(() => qty = qty > 1 ? qty - 1 : 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('$qty', style: const TextStyle(fontSize: 16)),
        ),
        _smallButton('+', () => setState(() => qty++)),
      ],
    );
  }

  Widget _smallButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
