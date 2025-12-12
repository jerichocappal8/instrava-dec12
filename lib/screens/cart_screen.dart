// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'address_edit_screen.dart';
import 'checkout_flow.dart'; // <-- make sure this exists at lib/screens/checkout_flow.dart

class CartScreen extends StatefulWidget {
  /// items: List of Map. Each map should include:
  /// - 'title' (String)
  /// - 'price' (String) e.g. "₹1500" or "$45.00"
  /// - 'image' (String) asset path
  /// - optional 'qty' (String or int)
  const CartScreen({Key? key, required this.items}) : super(key: key);

  final List<Map<String, dynamic>> items;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Work on a local mutable copy
  late List<Map<String, dynamic>> cart;

  // in-memory delivery address (editable)
  Map<String, String> _deliveryAddress = {
    'email': 'sample@example.com',
    'password': '',
    'pincode': '216',
    'address': "216 St Paul's Rd, London N1 2LL, UK",
    'city': 'London',
    'state': 'Select state',
    'country': 'UK',
    'bank_account': '',
    'account_holder': '',
    'ifsc': '',
  };

  @override
  void initState() {
    super.initState();
    cart = widget.items.map((e) => Map<String, dynamic>.from(e)).toList();

    // ensure qty keys exist as ints
    for (var it in cart) {
      if (it['qty'] == null) it['qty'] = 1;
      if (it['qty'] is String) it['qty'] = int.tryParse('${it['qty']}') ?? 1;
    }
  }

  // parse numeric value from price string, fallback 0
  double _parsePrice(String s) {
    final nums = RegExp(r'[\d\.,]+').stringMatch(s) ?? '';
    if (nums.isEmpty) return 0.0;
    // remove commas and parse
    final cleaned =
        nums.replaceAll(',', '').replaceAll('₹', '').replaceAll('\$', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double get subtotal {
    double sum = 0;
    for (var it in cart) {
      final price = _parsePrice(it['price']?.toString() ?? '');
      final qty = (it['qty'] is int)
          ? it['qty'] as int
          : int.tryParse('${it['qty']}') ?? 1;
      sum += price * qty;
    }
    return sum;
  }

  void _changeQty(int index, int newQty) {
    setState(() {
      cart[index]['qty'] = newQty < 1 ? 1 : newQty;
    });
  }

  void _removeItem(int index) {
    setState(() {
      cart.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFAEFB2); // pale yellow

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Checkout', style: TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Delivery Address card (tappable -> edit)
            _addressCard(),

            const SizedBox(height: 12),

            // Shopping list (scrolling)
            Expanded(
              child: cart.isEmpty
                  ? const Center(child: Text('Your cart is empty.'))
                  : ListView.separated(
                      itemBuilder: (context, index) => _cartItem(index),
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemCount: cart.length,
                    ),
            ),

            // Totals & Checkout
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          'Subtotal (${cart.length} item${cart.length > 1 ? 's' : ''})',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(_formatCurrency(subtotal),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: cart.isEmpty
                          ? null
                          : () {
                              // Navigate to the full Checkout / Payment flow
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CheckoutFlow(items: cart),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('CHECKOUT',
                          style:
                              TextStyle(color: Colors.black87, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _addressCard() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push<Map<String, String>?>(
          context,
          MaterialPageRoute(
              builder: (_) => AddressEditScreen(initial: _deliveryAddress)),
        );
        if (result != null) {
          setState(() => _deliveryAddress = Map<String, String>.from(result));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_on_outlined, color: Colors.black54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Delivery Address',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                      'Address :\n${_deliveryAddress['address']}\nContact : ${_deliveryAddress['email']}',
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                final result = await Navigator.push<Map<String, String>?>(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          AddressEditScreen(initial: _deliveryAddress)),
                );
                if (result != null) {
                  setState(() =>
                      _deliveryAddress = Map<String, String>.from(result));
                }
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartItem(int index) {
    final it = cart[index];
    final title = it['title'] ?? '';
    final priceStr = it['price']?.toString() ?? '';
    final image = it['image']?.toString() ?? '';
    final qty = (it['qty'] is int)
        ? it['qty'] as int
        : int.tryParse('${it['qty']}') ?? 1;
    final price = _parsePrice(priceStr);
    final total = price * qty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(image,
                      width: 92, height: 72, fit: BoxFit.cover)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    const Text('Variations : Black  •  Red',
                        style: TextStyle(color: Colors.black54, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(_formatCurrency(price),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                      onPressed: () => _removeItem(index),
                      icon: const Icon(Icons.delete_outline)),
                  const SizedBox(height: 4),
                  Text(_formatCurrency(total),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // qty + small total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _smallQtyButton('-', () => _changeQty(index, qty - 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('$qty',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  _smallQtyButton('+', () => _changeQty(index, qty + 1)),
                ],
              ),
              Text('Total Order ($qty) :',
                  style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallQtyButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  String _formatCurrency(double value) {
    // Basic formatting: show ₹ if input price looked like rupees or $ if dollars
    // We'll check first item price string for symbol heuristic
    final first = widget.items.isNotEmpty
        ? (widget.items.first['price']?.toString() ?? '')
        : '';
    if (first.contains('₹')) {
      return '₹${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)}';
    } else if (first.contains('\$')) {
      return '\$${value.toStringAsFixed(2)}';
    } else {
      // default show with 2 decimals
      return value.toStringAsFixed(2);
    }
  }
}
