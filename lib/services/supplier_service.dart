import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supplier_model.dart';

class SupplierService {
  static const String _baseUrl = 'http://10.0.2.2:8080/api/suppliers';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<List<Supplier>> getAllSuppliers() async {
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Supplier.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load suppliers: ${response.statusCode}');
    }
  }

  Future<Supplier> createSupplier(Supplier supplier) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: _headers,
      body: jsonEncode(supplier.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Supplier.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create supplier: ${response.statusCode}');
    }
  }


  Future<Supplier> updateSupplier(Supplier supplier) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${supplier.id}'),
      headers: _headers,
      body: jsonEncode(supplier.toJson()),
    );

    if (response.statusCode == 200) {
      return Supplier.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update supplier: ${response.statusCode}');
    }
  }


  Future<void> deleteSupplier(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete supplier: ${response.statusCode}');
    }
  }
}