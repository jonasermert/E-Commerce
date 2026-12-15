import 'dart:convert';

import 'package:http/http.dart' as http;

class EcommerceServices {
  Future<List<dynamic>> fetchProducts() => _fetch('/products');

  Future<List<dynamic>> fetchUsers() => _fetch('/users');

  Future<List<dynamic>> _fetch(String path) async {
    final response = await http
        .get(Uri.https('fakestoreapi.com', path))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('Request failed (${response.statusCode})');
    }
    return jsonDecode(response.body) as List<dynamic>;
  }
}
