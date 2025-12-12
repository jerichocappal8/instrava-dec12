// lib/screens/checkout_flow.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_model.dart';
import 'home_screen.dart'; // <<< ADDED: import HomeScreen from same folder

class CheckoutFlow extends StatefulWidget {
  const CheckoutFlow({super.key, required this.items});

  final List<Map<String, dynamic>> items;

  @override
  State<CheckoutFlow> createState() => _CheckoutFlowState();
}

class _CheckoutFlowState extends State<CheckoutFlow> {
  int _step = 0;
  int _selectedPayment = -1;

  final List<Map<String, String>> _paymentMethods = [
    {'label': 'VISA', 'detail': '**** **** **** 2109'},
    {'label': 'PayPal', 'detail': '****@paypal.com'},
    {'label': 'MasterCard', 'detail': '**** **** **** 2109'},
    {'label': 'Apple Pay', 'detail': '**** **** **** 2109'},
  ];

  double _parsePrice(String s) {
    final nums = RegExp(r'[\d\.,]+').stringMatch(s) ?? '';
    if (nums.isEmpty) return 0.0;
    final cleaned =
        nums.replaceAll(',', '').replaceAll('₹', '').replaceAll('\$', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double _orderTotalFromList(List<Map<String, dynamic>> items) {
    double sum = 0;
    for (var it in items) {
      final price = _parsePrice(it['price']?.toString() ?? '');
      final qty = (it['qty'] is int)
          ? it['qty'] as int
          : int.tryParse('${it['qty']}') ?? 1;
      sum += price * qty;
    }
    return sum;
  }

  String _formatCurrency(double v) {
    final first = widget.items.isNotEmpty
        ? (widget.items.first['price']?.toString() ?? '')
        : '';
    if (first.contains('₹')) {
      return '₹${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)}';
    } else if (first.contains('\$')) {
      return '\$${v.toStringAsFixed(2)}';
    } else {
      return v.toStringAsFixed(2);
    }
  }

  void _proceedToPayment() => setState(() => _step = 1);
  void _choosePayment(int i) => setState(() => _selectedPayment = i);

  Future<void> _continuePayment() async {
    if (_selectedPayment < 0) return;

    if (!mounted) return;
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()));
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pop(context);

    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const PaymentSuccessScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // Try to read provider cart if available; otherwise fall back to passed items
    List<Map<String, dynamic>> providerItems = [];
    try {
      final cartModel = Provider.of<CartModel>(context, listen: false);
      providerItems = cartModel.items;
    } catch (_) {
      // provider not present -> ignore
    }

    final items = widget.items.isNotEmpty ? widget.items : providerItems;
    final order = _orderTotalFromList(items);
    final shipping = (order <= 0) ? 0.0 : (order > 100 ? 0.0 : 5.0);
    final total = order + shipping;

    return Scaffold(
      appBar: AppBar(
        title: Text(_step == 0 ? 'Shopping Bag' : 'Checkout',
            style: const TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: _step == 0
          ? _buildShoppingBag(items, order, shipping)
          : _buildPaymentSelection(order, shipping, total),
      bottomNavigationBar: _step == 0 ? _bottomSummaryBar(total) : null,
    );
  }

  Widget _buildShoppingBag(
      List<Map<String, dynamic>> items, double order, double shipping) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Center(child: Text('Your cart is empty')),
          ),
        ...items.map((it) {
          final qty = (it['qty'] is int)
              ? it['qty'] as int
              : int.tryParse('${it['qty']}') ?? 1;
          final price = _parsePrice(it['price']?.toString() ?? '');
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
              children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(it['image'] ?? '',
                        width: 92, height: 72, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(it['title'] ?? '',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(it['price']?.toString() ?? '',
                            style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 6),
                        Text('Qty $qty • Delivery by 10 May 20XX',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 12)),
                      ]),
                ),
                Text(_formatCurrency(price * qty),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
              ]),
          child: Row(children: [
            const Icon(Icons.local_offer_outlined),
            const SizedBox(width: 12),
            const Expanded(child: Text('Apply Coupons')),
            TextButton(
                onPressed: () {},
                child:
                    const Text('Select', style: TextStyle(color: Colors.pink)))
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
              ]),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Order Payment Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Order Amounts'),
              Text(_formatCurrency(order))
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Convenience'),
              Text('Free', style: TextStyle(color: Colors.pink))
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Delivery Fee'),
              Text(shipping == 0 ? 'Free' : _formatCurrency(shipping))
            ]),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Order Total',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(_formatCurrency(order + shipping),
                  style: const TextStyle(fontWeight: FontWeight.bold))
            ]),
            const SizedBox(height: 6),
            const Text('EMI Available',
                style: TextStyle(color: Colors.black54)),
          ]),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _bottomSummaryBar(double total) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(children: [
        Expanded(
            child: Text(_formatCurrency(total),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16))),
        const SizedBox(width: 12),
        ElevatedButton(
            onPressed: _proceedToPayment,
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFAEFB2),
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            child: const Text('Proceed to Payment',
                style: TextStyle(color: Colors.black87))),
      ]),
    );
  }

  Widget _buildPaymentSelection(double order, double shipping, double total) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2))
                ]),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _rowKeyValue('Order', _formatCurrency(order)),
              const SizedBox(height: 6),
              _rowKeyValue('Shipping',
                  shipping == 0 ? 'Free' : _formatCurrency(shipping)),
              const Divider(),
              _rowKeyValue('Total', _formatCurrency(total),
                  valueStyle: const TextStyle(fontWeight: FontWeight.bold))
            ])),
        const SizedBox(height: 16),
        Align(
            alignment: Alignment.centerLeft,
            child: const Text('Payment',
                style: TextStyle(fontWeight: FontWeight.bold))),
        const SizedBox(height: 8),
        Expanded(
            child: ListView.separated(
                itemCount: _paymentMethods.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final m = _paymentMethods[i];
                  final selected = i == _selectedPayment;
                  return GestureDetector(
                      onTap: () => _choosePayment(i),
                      child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: selected ? Colors.white : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: selected
                                      ? Colors.pink
                                      : Colors.transparent),
                              boxShadow: selected
                                  ? const [
                                      BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 6,
                                          offset: Offset(0, 2))
                                    ]
                                  : null),
                          child: Row(children: [
                            CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Text(m['label']!.substring(0, 1),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(m['label']!,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600))),
                            Text(m['detail'] ?? '',
                                style: const TextStyle(color: Colors.black54)),
                            const SizedBox(width: 8),
                            if (selected)
                              const Icon(Icons.check_circle, color: Colors.pink)
                          ])));
                })),
        const SizedBox(height: 12),
        SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                onPressed: _selectedPayment < 0 ? null : _continuePayment,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFAEFB2),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8))),
                child: const Text('Continue',
                    style: TextStyle(color: Colors.white)))),
      ]),
    );
  }

  Widget _rowKeyValue(String key, String value, {TextStyle? valueStyle}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(key, style: const TextStyle(color: Colors.black54)),
      Text(value, style: valueStyle ?? const TextStyle(color: Colors.black87))
    ]);
  }
}

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // clear cart here (optional) — wrapped in try so provider isn't required
    try {
      final cart = Provider.of<CartModel>(context, listen: false);
      cart.clear();
    } catch (_) {}

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFFAEFB2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 64, color: Colors.white),
            ),
            const SizedBox(height: 24),
            const Text(
              'Payment done successfully.',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false, // remove checkout stack
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.black12),
                ),
              ),
              child: const Text('OK', style: TextStyle(color: Colors.black87)),
            ),
          ],
        ),
      ),
    );
  }
}
