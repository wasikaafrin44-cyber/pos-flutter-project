class Supplier {
  final int? id;
  final String name;
  final String contactPerson;
  final String email;
  final String phone;
  final String category;

  Supplier({
    this.id,
    required this.name,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.category,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      contactPerson: json['contactPerson'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'contactPerson': contactPerson,
      'email': email,
      'phone': phone,
      'category': category,
    };
  }

  Supplier copyWith({
    int? id,
    String? name,
    String? contactPerson,
    String? email,
    String? phone,
    String? category,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      category: category ?? this.category,
    );
  }
}