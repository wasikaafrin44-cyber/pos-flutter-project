import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';

class CategoryService {
  // Accessing host localhost from Android emulator
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Category>> getCategories() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/categories'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Category.fromJson(j))
            .toList();
      }
    } catch (e) {
      print('Error getting categories: $e');
    }
    return [];
  }

  Future<Category?> addCategory(Category category) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/categories'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(category.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        return Category.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error adding category: $e');
    }
    return null;
  }

  Future<Category?> updateCategory(Category category) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/categories/${category.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(category.toJson()),
      );
      if (res.statusCode == 200) {
        return Category.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error updating category: $e');
    }
    return null;
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final res =
      await http.delete(Uri.parse('$baseUrl/categories/$id'));
      return res.statusCode == 204;
    } catch (e) {
      print('Error deleting category: $e');
    }
    return false;
  }
}
