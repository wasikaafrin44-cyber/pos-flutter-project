class Category {
  final int id;
  final String name;
  final String description;
  final String status;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    status: json['status'] ?? 'Active',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'status': status,
  };

  Category copyWith(
      {int? id, String? name, String? description, String? status}) =>
      Category(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        status: status ?? this.status,
      );
}