import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_model.dart';

class DashboardService {
  // Use 10.0.2.2 to access the host's localhost from the Android emulator
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  Future<DashboardSummary> loadDashboardData() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/dashboard/summary'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return DashboardSummary.fromJson(jsonDecode(response.body));
      }
      return DashboardSummary.empty();
    } catch (e) {
      // Fallback when backend is offline
      return DashboardSummary.empty();
    }
  }
}
