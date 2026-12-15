import 'package:ecommerce/screens/pages/shopping_cart.dart';
import 'package:ecommerce/screens/product_details.dart';
import 'package:ecommerce/screens/widgets/skeleton_product_card.dart';
import 'package:ecommerce/services/services.dart';
import 'package:ecommerce/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const product = {
  'id': 42,
  'title': 'Demo product',
  'price': 9.99,
  'image': 'https://example.invalid/item.png',
  'description': 'Test',
  'rating': {'rate': 4.5, 'count': 8},
};

void main() {
  test('lädt den Katalog über HTTPS', () async {
    final products = await http.runWithClient(
      () => EcommerceServices().fetchProducts(),
      () => MockClient((request) async {
        expect(request.url.toString(), 'https://fakestoreapi.com/products');
        return http.Response('[{"id":42}]', 200);
      }),
    );
    expect(products.single['id'], 42);
  });

  test('meldet einen Serverfehler beim Abruf der Profile', () async {
    await expectLater(
      http.runWithClient(
        () => EcommerceServices().fetchUsers(),
        () => MockClient((_) async => http.Response('', 503)),
      ),
      throwsA(isA<http.ClientException>()),
    );
  });

  testWidgets('beendet den Starttimer beim Verlassen der Seite', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Splash()));
    expect(find.text('E-Commerce App'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ladeplatzhalter passt auf schmale Displays', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(width: 288, child: SkeletonProductCard()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ignoriert fehlende Produkte und ungültige Mengen', (tester) async {
    SharedPreferences.setMockInitialValues({
      'product_id_1': 2,
      'product_id_42': -1,
    });
    await tester.pumpWidget(
      const MaterialApp(home: ShoppingCart(products: [product])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('lädt Mengen nach und entfernt das Produkt', (tester) async {
    SharedPreferences.setMockInitialValues({'product_id_42': 1});
    await tester.pumpWidget(const MaterialApp(home: ShoppingCart(products: [])));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      const MaterialApp(home: ShoppingCart(products: [product])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Demo product'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('product_id_42'), 1);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(prefs.getInt('product_id_42'), 2);
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(prefs.containsKey('product_id_42'), isFalse);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('Kauf bleibt eine Demo ohne Bestellung', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProductDetails(product: product)),
    );
    await tester.ensureVisible(find.text('Buy Now'));
    await tester.tap(find.text('Buy Now'));
    await tester.pump();
    expect(find.text('Demo only. No order will be placed.'), findsOneWidget);
  });
}
