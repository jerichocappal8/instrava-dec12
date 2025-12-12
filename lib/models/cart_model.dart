// lib/models/cart_model.dart
import 'package:flutter/foundation.dart';

class CartModel extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  void addItem(Map<String, dynamic> item) {
    final id = item['id']?.toString();
    if (id != null) {
      final idx = _items.indexWhere((e) => e['id']?.toString() == id);
      if (idx >= 0) {
        _items[idx]['qty'] = (_items[idx]['qty'] ?? 1) + (item['qty'] ?? 1);
        notifyListeners();
        return;
      }
    }
    final copy = Map<String, dynamic>.from(item);
    copy['qty'] = (copy['qty'] is int)
        ? copy['qty']
        : int.tryParse('${copy['qty']}') ?? 1;
    _items.add(copy);
    notifyListeners();
  }

  void removeItemAt(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void updateQty(int index, int qty) {
    if (index >= 0 && index < _items.length) {
      _items[index]['qty'] = qty < 1 ? 1 : qty;
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  double _parsePrice(String s) {
    final nums = RegExp(r'[\d\.,]+').stringMatch(s) ?? '';
    if (nums.isEmpty) return 0.0;
    final cleaned =
        nums.replaceAll(',', '').replaceAll('₹', '').replaceAll('\$', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double get subtotal {
    double sum = 0;
    for (final it in _items) {
      final price = _parsePrice(it['price']?.toString() ?? '');
      final qty = (it['qty'] is int)
          ? it['qty'] as int
          : int.tryParse('${it['qty']}') ?? 1;
      sum += price * qty;
    }
    return sum;
  }
}
