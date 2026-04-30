import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee_model.dart';

class EmployeeService {
  static const String _baseUrl = 'http://10.0.2.2:8080/api/employees';

  // ── GET all employees ─────────────────────────────────────────
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => EmployeeModel.fromJson(json)).toList();
      }
      throw Exception('Failed to load employees: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching employees: $e');
    }
  }

  // ── POST create employee ──────────────────────────────────────
  Future<EmployeeModel> addEmployee(EmployeeModel employee) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(employee.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return EmployeeModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to add employee: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error adding employee: $e');
    }
  }

  // ── PUT update employee ───────────────────────────────────────
  Future<EmployeeModel> updateEmployee(EmployeeModel employee) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/${employee.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(employee.toJson()),
      );
      if (response.statusCode == 200) {
        return EmployeeModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to update employee: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error updating employee: $e');
    }
  }

  // ── DELETE employee ───────────────────────────────────────────
  Future<bool> deleteEmployee(int id) async {
    try {
      final response = await http.delete(Uri.parse('$_baseUrl/$id'));
      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      }
      throw Exception('Failed to delete employee: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error deleting employee: $e');
    }
  }
}