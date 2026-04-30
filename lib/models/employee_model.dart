class EmployeeModel {
  final int id;
  final String name;
  final String role;
  final String outlet;
  final String email;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.role,
    required this.outlet,
    required this.email,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      outlet: json['outlet'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'outlet': outlet,
      'email': email,
    };
  }

  EmployeeModel copyWith({
    int? id,
    String? name,
    String? role,
    String? outlet,
    String? email,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      outlet: outlet ?? this.outlet,
      email: email ?? this.email,
    );
  }
}