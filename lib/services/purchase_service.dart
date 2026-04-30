import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/purchase_model.dart';

class PurchaseService {

  static const String _base = 'http://10.0.2.2:8080/api';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };


  Future<List<Purchase>> getAllPurchases() async {
    final res =
    await http.get(Uri.parse('$_base/purchases'), headers: _headers);
    if (res.statusCode == 200) {
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) => Purchase.fromJson(e)).toList();
    }
    throw Exception('Failed to load purchases (${res.statusCode})');
  }

  /// Single POST with nested items — backend handles stock increase + price update
  Future<Purchase> createPurchase(Purchase purchase) async {
    final res = await http.post(
      Uri.parse('$_base/purchases'),
      headers: _headers,
      body: jsonEncode(purchase.toJson()),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Purchase.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to create purchase (${res.statusCode})');
  }

  Future<void> deletePurchase(int id) async {
    final res = await http.delete(
      Uri.parse('$_base/purchases/$id'),
      headers: _headers,
    );
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete purchase (${res.statusCode})');
    }
  }

//for supplier segment
  Future<List<SupplierOption>> getSuppliers() async {
    final res =
    await http.get(Uri.parse('$_base/suppliers'), headers: _headers);
    if (res.statusCode == 200) {
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) => SupplierOption.fromJson(e)).toList();
    }
    throw Exception('Failed to load suppliers (${res.statusCode})');
  }

//for product segment
  Future<List<ProductOption>> getProducts() async {
    final res =
    await http.get(Uri.parse('$_base/products'), headers: _headers);
    if (res.statusCode == 200) {
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) => ProductOption.fromJson(e)).toList();
    }
    throw Exception('Failed to load products (${res.statusCode})');
  }
}