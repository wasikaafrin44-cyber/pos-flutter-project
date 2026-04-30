class RecentSale {
  final int id;
  final String customerName;
  final String date;
  final double total;
  final String status;

  RecentSale({
    required this.id,
    required this.customerName,
    required this.date,
    required this.total,
    required this.status,
  });

  factory RecentSale.fromJson(Map<String, dynamic> json) {
    return RecentSale(
      id: json['id'],
      customerName: json['customerName'] ?? 'Walk-in',
      date: json['date'] ?? '',
      total: (json['total'] ?? 0).toDouble(),
      status: json['status'] ?? 'Pending',
    );
  }
}

class DashboardSummary {
  final double totalSalesToday;
  final int productTypesCount;
  final int lowStockAlertCount;
  final int customersPurchasedToday;
  final int lowStockThreshold;
  final List<RecentSale> recentSales;

  DashboardSummary({
    required this.totalSalesToday,
    required this.productTypesCount,
    required this.lowStockAlertCount,
    required this.customersPurchasedToday,
    required this.lowStockThreshold,
    required this.recentSales,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalSalesToday: (json['totalSalesToday'] ?? 0).toDouble(),
      productTypesCount: json['productTypesCount'] ?? 0,
      lowStockAlertCount: json['lowStockAlertCount'] ?? 0,
      customersPurchasedToday: json['customersPurchasedToday'] ?? 0,
      lowStockThreshold: json['lowStockThreshold'] ?? 10,
      recentSales: (json['recentSales'] as List<dynamic>? ?? [])
          .map((s) => RecentSale.fromJson(s))
          .toList(),
    );
  }

  // ✅ Empty/fallback state
  factory DashboardSummary.empty() {
    return DashboardSummary(
      totalSalesToday: 0,
      productTypesCount: 0,
      lowStockAlertCount: 0,
      customersPurchasedToday: 0,
      lowStockThreshold: 10,
      recentSales: [],
    );
  }
}