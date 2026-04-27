import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderService {
  // Use 10.0.2.2 for Android Emulator to reach your computer's localhost
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<List<Order>> getOrders() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/orders'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List)
            .map((j) => Order.fromJson(j))
            .toList();
      }
    } catch (e) {
      print('Error getting orders: $e');
    }
    return [];
  }

  Future<Order?> createOrder(Order order) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(order.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        return Order.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Error creating order: $e');
    }
    return null;
  }

  Future<bool> updateStatus(int id, String status) async {
    try {
      final res = await http.patch(
        Uri.parse('$baseUrl/orders/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('Error updating order status: $e');
    }
    return false;
  }
}
