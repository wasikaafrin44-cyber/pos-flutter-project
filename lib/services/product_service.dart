import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductService {
  // Use 10.0.2.2 for Android Emulator, localhost for iOS/Web
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Product>> getProducts() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/products'))
          .timeout(const Duration(seconds: 7));
      
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Product.fromJson(j))
            .toList();
      }
    } catch (e) {
      print('DEBUG: Error getting products: $e');
    }
    return [];
  }

  Future<Product?> addProduct(Product product) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      ).timeout(const Duration(seconds: 10));

      print('DEBUG: Add Product Status: ${res.statusCode}');
      print('DEBUG: Add Product Response: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        return Product.fromJson(jsonDecode(res.body));
      } else {
        print('DEBUG: Server rejected product with status ${res.statusCode}');
      }
    } catch (e) {
      print('DEBUG: Network error adding product: $e');
    }
    return null;
  }

  Future<Product?> updateProduct(Product product) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/products/${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 || res.statusCode == 201) {
        return Product.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('DEBUG: Error updating product: $e');
    }
    return null;
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/products/$id'))
          .timeout(const Duration(seconds: 7));
      return res.statusCode == 204 || res.statusCode == 200;
    } catch (e) {
      print('DEBUG: Error deleting product: $e');
    }
    return false;
  }
}
