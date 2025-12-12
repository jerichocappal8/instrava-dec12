// lib/screens/wishlist_screen.dart
import 'package:flutter/material.dart';

/// A simple wishlist page that:
/// - Accepts an optional list of items (each is Map<String,String> like in HomeScreen)
/// - Shows empty state when no items
/// - Allows removing single items (swipe-to-dismiss or trash icon)
/// - Allows clearing all (with confirmation)
///
/// Usage:
/// - Navigate with an empty wishlist:
///     Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen()));
///
/// - Or pass items from HomeScreen:
///     Navigator.push(context,
///       MaterialPageRoute(builder: (_) => WishlistScreen(items: wishlistItems)));
class WishlistScreen extends StatefulWidget {
  // Optional list of items. Each item expects at least 'id','title','price','image' keys.
  final List<Map<String, String>>? items;

  const WishlistScreen({super.key, this.items});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // Local copy so we can mutate (remove/clear) without changing the caller's list.
  late List<Map<String, String>> _items;

  @override
  void initState() {
    super.initState();
    // If caller passed items, copy them; otherwise start empty.
    _items = widget.items != null
        ? List.from(widget.items!)
        : <Map<String, String>>[];
  }

  // Remove single item by index
  void _removeAt(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));

    // small undo snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removed['title'] ?? 'Item'} removed from wishlist'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _items.insert(index, removed));
          },
        ),
      ),
    );
  }

  // Clear all items with confirmation
  Future<void> _clearAll() async {
    if (_items.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear wishlist'),
        content: const Text(
            'Are you sure you want to remove all items from your wishlist?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear',
                  style: TextStyle(color: Color(0xFFFF6B9D)))),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _items.clear());
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Wishlist cleared')));
    }
  }

  // Build single wishlist tile
  Widget _buildTile(int index) {
    final item = _items[index];
    return Dismissible(
      key: ValueKey(item['id'] ?? index),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeAt(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: const BoxDecoration(
            color: Color(0xFFFF6B9D),
            borderRadius: BorderRadius.all(Radius.circular(12))),
        child: const Icon(Icons.delete_forever, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: (item['image'] != null && item['image']!.isNotEmpty)
                ? Image.asset(item['image']!,
                    width: 64, height: 64, fit: BoxFit.cover)
                : Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFF5F5F5),
                    child: const Icon(Icons.image_not_supported)),
          ),
          title: Text(
            item['title'] ?? 'Unknown',
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Color(0xFF2D3142)),
          ),
          subtitle: Text(item['price'] ?? '',
              style: const TextStyle(color: Color(0xFF9E9E9E))),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFF9E9E9E)),
            onPressed: () => _removeAt(index),
          ),
          onTap: () {
            // If you have ProductDetailScreen and want to navigate to details:
            // Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: item)));
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tapped ${item['title'] ?? 'item'}')));
          },
        ),
      ),
    );
  }

  // Empty-state widget with CTA
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // You can swap this image with a nicer illustration in assets
            const Icon(Icons.favorite_border,
                size: 64, color: Color(0xFF9E9E9E)),
            const SizedBox(height: 16),
            const Text('Your wishlist is empty',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3142))),
            const SizedBox(height: 8),
            const Text(
              'Tap the heart icon on a product to add it here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // go back to shop/home
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B9D),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                child: Text('Shop now'),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist',
            style: TextStyle(
                color: Color(0xFF2D3142), fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D3142)),
        actions: [
          // Clear all button
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever_outlined,
                  color: Color(0xFF9E9E9E)),
              onPressed: _clearAll,
              tooltip: 'Clear all',
            )
        ],
      ),
      body: _items.isEmpty
          ? _emptyState()
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: _items.length,
              itemBuilder: (context, i) => _buildTile(i),
            ),
    );
  }
}
