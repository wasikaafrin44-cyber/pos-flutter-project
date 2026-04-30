import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/brand_model.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';
import '../services/brand_service.dart';
import '../widgets/app_drawer.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final ProductService _productService = ProductService();
  final CategoryService _categoryService = CategoryService();
  final BrandService _brandService = BrandService();

  List<Product> _products = [];
  List<Product> _filtered = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _productService.getProducts(),
        _categoryService.getCategories(),
        _brandService.getBrands(),
      ]);

      final products = results[0] as List<Product>;
      final categories = results[1] as List<Category>;
      final brands = results[2] as List<Brand>;

      for (final p in products) {
        final catMatch = categories.where((c) => c.id == p.categoryId);
        p.category = catMatch.isNotEmpty ? catMatch.first.name : 'Unknown';

        final brandMatch = brands.where((b) => b.id == p.brandId);
        p.brand = brandMatch.isNotEmpty ? brandMatch.first.name : 'Unknown';
      }

      if (mounted) {
        setState(() {
          _products = products;
          _filtered = products;
          _categories = categories;
          _brands = brands;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _filtered = _products
          .where((p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              (p.category ?? '').toLowerCase().contains(query.toLowerCase()) ||
              (p.brand ?? '').toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  double get _totalInventoryValue => _products.fold(0, (sum, p) => sum + (p.price * p.stock));
  int get _outOfStockCount => _products.where((p) => p.stock == 0).length;
  int get _lowStockCount => _products.where((p) => p.stock > 0 && p.stock <= 5).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(
        userRole: 'ADMIN',
        userEmail: 'admin@pos.com',
        currentRoute: '/reports/stock',
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.notes, color: Color(0xFF4f46e5)),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Stock Report',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 18)),
        actions: [
          IconButton(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh, color: Colors.black54),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAll,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSummaryGrid(),
                          const SizedBox(height: 20),
                          _buildSearchBar(),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Inventory List',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueGrey.shade800)),
                              Text('${_filtered.length} Items',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  _filtered.isEmpty
                      ? const SliverFillRemaining(
                          child: Center(child: Text('No products found matching search.')),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildStockItemCard(_filtered[index]),
                              childCount: _filtered.length,
                            ),
                          ),
                        ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        _buildStatCard('Total Value', '৳${_totalInventoryValue.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined, Colors.indigo),
        _buildStatCard('Unique Items', '${_products.length}', Icons.category_outlined, Colors.blue),
        _buildStatCard('Low Stock', '$_lowStockCount', Icons.trending_down, Colors.orange),
        _buildStatCard('Out of Stock', '$_outOfStockCount', Icons.error_outline, Colors.red),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
      ),
      child: TextField(
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: 'Search stock...',
          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildStockItemCard(Product p) {
    final double itemValue = p.price * p.stock;
    Color statusColor = Colors.green;
    String statusText = 'In Stock';

    if (p.stock == 0) {
      statusColor = Colors.red;
      statusText = 'Out of Stock';
    } else if (p.stock <= 5) {
      statusColor = Colors.orange;
      statusText = 'Low Stock';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.inventory_2, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${p.category} · ${p.brand}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Qty: ${p.stock}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('৳${p.price.toStringAsFixed(2)} / unit', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Inventory Value', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                Text('৳${itemValue.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
