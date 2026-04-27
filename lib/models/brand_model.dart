class Brand {
  final int id;
  final String name;
  final String origin;
  final String status;

  Brand({
    required this.id,
    required this.name,
    required this.origin,
    required this.status,
  });

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    origin: json['origin'] ?? '',
    status: json['status'] ?? 'Active',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'origin': origin,
    'status': status,
  };

  Brand copyWith({int? id, String? name, String? origin, String? status}) =>
      Brand(
        id: id ?? this.id,
        name: name ?? this.name,
        origin: origin ?? this.origin,
        status: status ?? this.status,
      );
}