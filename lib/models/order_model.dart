class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] is int ? json['productId'] : int.tryParse(json['productId']?.toString() ?? '0') ?? 0,
    productName: json['productName']?.toString() ?? '',
    quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
    price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'price': price,
  };
}

class Order {
  final int id;
  final String customerName;
  final int? customerId;
  final String date;
  final String status;
  final double subtotal;
  final double discount;
  final double tax;
  final double finalTotal;
  final double total;
  final String paymentMethod;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.customerName,
    this.customerId,
    required this.date,
    required this.status,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.finalTotal,
    required this.total,
    required this.paymentMethod,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
    customerName: json['customerName']?.toString() ?? 'Walk-in',
    customerId: json['customerId'] is int ? json['customerId'] : int.tryParse(json['customerId']?.toString() ?? ''),
    date: json['date']?.toString() ?? '',
    status: json['status']?.toString() ?? 'Pending',
    subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
    discount: double.tryParse(json['discount']?.toString() ?? '0') ?? 0.0,
    tax: double.tryParse(json['tax']?.toString() ?? '0') ?? 0.0,
    finalTotal: double.tryParse((json['finalTotal'] ?? json['total'] ?? '0').toString()) ?? 0.0,
    total: double.tryParse(json['total']?.toString() ?? '0') ?? 0.0,
    paymentMethod: json['paymentMethod']?.toString() ?? 'CASH',
    items: (json['items'] is List)
        ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList()
        : [],
  );

  Map<String, dynamic> toJson() => {
    'customerName': customerName,
    if (customerId != null) 'customerId': customerId,
    'date': date,
    'status': status,
    'subtotal': subtotal,
    'discount': discount,
    'tax': tax,
    'finalTotal': finalTotal,
    'total': total,
    'paymentMethod': paymentMethod,
    'items': items.map((i) => i.toJson()).toList(),
  };
}
