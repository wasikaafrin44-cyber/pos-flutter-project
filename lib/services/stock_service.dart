import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../models/stock_model.dart';

class StockService {
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Product>> getProducts() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/products'))
          .timeout(const Duration(seconds: 5));

      print('Get Products Status: ${res.statusCode}');

      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Product.fromJson(j))
            .toList();
      }
    } catch (e) {
      print('Error getting products: $e');
    }
    return [];
  }

  Future<Stock?> addProduct(Stock product) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );

      print('Add Product Status: ${res.statusCode}');
      print('Add Product Response: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        return Stock.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error adding product: $e');
    }
    return null;
  }

  Future<Product?> updateProduct(Stock product) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/products/${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );
      if (res.statusCode == 200) {
        return Product.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error updating product: $e');
    }
    return null;
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/products/$id'));
      return res.statusCode == 204;
    } catch (e) {
      print('Error deleting product: $e');
    }
    return false;
  }
}
