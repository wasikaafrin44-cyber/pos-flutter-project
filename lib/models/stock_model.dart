class Stock {
  final int id;
  final String name;
  final int categoryId;
  final int brandId;
  final double price;
  final int stock;
  String? category;
  String? brand;
  String? image;


  Stock({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.brandId,
    required this.price,
    required this.stock,
    this.category,
    this.brand,
    this.image,
  });

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    categoryId: json['categoryId'] ?? 0,
    brandId: json['brandId'] ?? 0,
    price: (json['price'] ?? 0).toDouble(),
    stock: json['stock'] ?? 0,
    image: json['image'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'categoryId': categoryId,
    'brandId': brandId,
    'price': price,
    'stock': stock,
    if (image != null) 'image': image,
  };
}