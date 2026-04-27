import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/brand_model.dart';

class BrandService {
  // Use 10.0.2.2 for Android Emulator to reach your computer's localhost
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Brand>> getBrands() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/brands'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Brand.fromJson(j))
            .toList();
      }
    } catch (e) {
      print('Error getting brands: $e');
    }
    return [];
  }

  Future<Brand?> addBrand(Brand brand) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/brands'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(brand.toJson()),
      );
      
      print('Add Brand Status: ${res.statusCode}');
      print('Add Brand Response: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        return Brand.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error adding brand: $e');
    }
    return null;
  }

  Future<Brand?> updateBrand(Brand brand) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/brands/${brand.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(brand.toJson()),
      );
      if (res.statusCode == 200) {
        return Brand.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error updating brand: $e');
    }
    return null;
  }

  Future<bool> deleteBrand(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/brands/$id'));
      return res.statusCode == 204;
    } catch (e) {
      print('Error deleting brand: $e');
    }
    return false;
  }
}
