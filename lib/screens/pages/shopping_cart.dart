import 'package:ecommerce/screens/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShoppingCart extends StatefulWidget {
  final List products;
  const ShoppingCart({super.key, required this.products});
  @override
  State<StatefulWidget> createState() => ShoppingCartState();
}

class ShoppingCartState extends State<ShoppingCart> {
  List<Map<String, dynamic>> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _getCartItems();
  }

  @override
  void didUpdateWidget(covariant ShoppingCart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.products != oldWidget.products) _getCartItems();
  }

  Future<void> _getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final items = <Map<String, dynamic>>[];
    for (final product in widget.products) {
      final id = product['id'].toString();
      final quantity = prefs.get('product_id_$id');
      if (quantity is! int || quantity < 1) continue;
      items.add({
        'id': id,
        'title': product['title'],
        'image': product['image'],
        'price': product['price'],
        'quantity': quantity,
      });
    }
    setState(() => _cartItems = items);
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    final prefs = await SharedPreferences.getInstance();
    if (newQuantity < 1) return;
    await prefs.setInt('product_id_$productId', newQuantity);
    _getCartItems();
  }

  Future<void> deleteQuantity(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('product_id_$productId');
    _getCartItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Shopping Cart"),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: _cartItems.isEmpty
            ? Center(
                child: Text(
                  widget.products.isEmpty
                      ? 'Cart unavailable until the catalog loads'
                      : 'Your cart is empty',
                ),
              )
            : ListView.separated(
              itemBuilder: (context, index) {
                final item = _cartItems[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.network(
                          item['image'],
                          height: 100,
                          width: 100,
                          errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item['price'].toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: item['quantity'] == 1 ? null : () {
                                      updateQuantity(
                                        item['id'],
                                        item['quantity'] - 1,
                                      );
                                    },
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text('${item['quantity']}'),
                                  IconButton(
                                    onPressed: () {
                                      updateQuantity(
                                        item['id'],
                                        item['quantity'] + 1,
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      deleteQuantity(item['id']);
                                    },
                                    icon: const Icon(Icons.delete),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: _cartItems.length,
            ),
      ),
    );
  }
}
