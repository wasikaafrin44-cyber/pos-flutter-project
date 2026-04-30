import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/role_model.dart';

class RoleService {
  static const String _baseUrl = 'http://10.0.2.2:8080/api/roles';



//for all roles

  Future<List<RoleModel>> getRoles() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => RoleModel.fromJson(json)).toList();
      }
      throw Exception('Failed to load roles: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching roles: $e');
    }
  }



  Future<RoleModel> addRole(RoleModel role) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(role.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return RoleModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to add role: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error adding role: $e');
    }
  }


  Future<RoleModel> updateRole(RoleModel role) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/${role.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(role.toJson()),
      );
      if (response.statusCode == 200) {
        return RoleModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to update role: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error updating role: $e');
    }
  }


  Future<bool> deleteRole(int id) async {
    try {
      final response = await http.delete(Uri.parse('$_baseUrl/$id'));
      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      }
      throw Exception('Failed to delete role: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error deleting role: $e');
    }
  }
}