import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';

class CustomerService {
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Customer>> getCustomers() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/customers'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Customer.fromJson(j))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Customer?> addCustomer(Customer customer) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/customers'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(customer.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        return Customer.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }

  Future<Customer?> updateCustomer(Customer customer) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/customers/${customer.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(customer.toJson()),
      );
      if (res.statusCode == 200) {
        return Customer.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }

  Future<bool> deleteCustomer(int id) async {
    try {
      final res =
      await http.delete(Uri.parse('$baseUrl/customers/$id'));
      return res.statusCode == 204;
    } catch (_) {}
    return false;
  }
}