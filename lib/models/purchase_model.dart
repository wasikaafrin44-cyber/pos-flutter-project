// ─── PURCHASE ITEM ────────────────────────────────────────────────────────────

class PurchaseItem {
  final int? id;
  final int? productId;
  final String productName;
  final int quantity;
  final double purchasePrice;

  PurchaseItem({
    this.id,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.purchasePrice,
  });

  double get subtotal => quantity * purchasePrice;

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      id: json['id'] as int?,
      productId: json['productId'] as int?,
      productName: json['productName'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (productId != null) 'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'purchasePrice': purchasePrice,
  };
}

// ─── PURCHASE ─────────────────────────────────────────────────────────────────

class Purchase {
  final int? id;
  final int? supplierId;
  final String date; // ISO format yyyy-MM-dd — matches Spring Boot LocalDate
  final double totalAmount;
  final String status; // Received | Pending | Ordered
  final List<PurchaseItem> items;

  Purchase({
    this.id,
    this.supplierId,
    required this.date,
    required this.totalAmount,
    required this.status,
    required this.items,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return Purchase(
      id: json['id'] as int?,
      supplierId: json['supplierId'] as int?,
      date: json['date'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? '',
      items: rawItems.map((e) => PurchaseItem.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (supplierId != null) 'supplierId': supplierId,
    'date': date,
    'totalAmount': totalAmount,
    'status': status,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

// ─── SUPPLIER OPTION (dropdown) ───────────────────────────────────────────────

class SupplierOption {
  final int id;
  final String name;

  SupplierOption({required this.id, required this.name});

  factory SupplierOption.fromJson(Map<String, dynamic> json) {
    return SupplierOption(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupplierOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─── PRODUCT OPTION (dropdown) ────────────────────────────────────────────────

class ProductOption {
  final int id;
  final String name;
  final double price;
  final int stock;

  ProductOption({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  factory ProductOption.fromJson(Map<String, dynamic> json) {
    return ProductOption(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int? ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
