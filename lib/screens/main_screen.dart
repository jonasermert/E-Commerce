import 'package:ecommerce/screens/pages/home_page.dart';
import 'package:ecommerce/screens/pages/shopping_cart.dart';
import 'package:ecommerce/screens/pages/users_list.dart';
import 'package:ecommerce/services/services.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<StatefulWidget> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  final _pageController = PageController();
  bool _catalogFailed = false;
  int _selectedIndex = 0;
  List<dynamic> _products = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    if (_catalogFailed) setState(() => _catalogFailed = false);
    try {
      final products = await EcommerceServices().fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _catalogFailed = products.isEmpty;
      });
    } catch (_) {
      if (mounted) setState(() => _catalogFailed = true);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.deepOrange,
        backgroundColor: Colors.black87,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Users'),
        ],
        onTap: _pageController.jumpToPage,
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        children: [
          if (_catalogFailed)
            Center(
              child: OutlinedButton(
                onPressed: _fetchProducts,
                child: const Text('Catalog unavailable. Try again'),
              ),
            )
          else
            HomePage(products: _products),
          ShoppingCart(products: _products),
          const UsersList(),
        ],
      ),
    );
  }
}
