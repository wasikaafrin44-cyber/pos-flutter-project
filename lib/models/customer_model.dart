class Customer {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String type;
  final String? joinDate;
  final int loyaltyPoints;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.type,
    this.joinDate,
    required this.loyaltyPoints,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    type: json['type'] ?? 'Regular',
    joinDate: json['joinDate'],
    loyaltyPoints: json['loyaltyPoints'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'type': type,
    'loyaltyPoints': loyaltyPoints,
  };
}