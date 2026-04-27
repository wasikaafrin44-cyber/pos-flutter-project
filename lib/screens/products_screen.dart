import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/brand_model.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';
import '../services/brand_service.dart';
import '../widgets/app_drawer.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _productService = ProductService();
  final CategoryService _categoryService = CategoryService();
  final BrandService _brandService = BrandService();

  List<Product> _products = [];
  List<Product> _filtered = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _isLoading = true;
  bool _alertDismissed = false;
  final _searchCtrl = TextEditingController();

  // ── Stats ─────────────────────────────────────────────────────
  int get _totalProducts => _products.length;
  int get _outOfStock => _products.where((p) => p.stock == 0).length;
  List<Product> get _lowStock =>
      _products.where((p) => p.stock > 0 && p.stock < 3).toList();
  bool get _showAlert => !_alertDismissed && _lowStock.isNotEmpty;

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

      // Enrich products safely
      for (final p in products) {
        // Find category name
        final catMatch = categories.where((c) => c.id == p.categoryId);
        p.category = catMatch.isNotEmpty ? catMatch.first.name : 'Unknown';

        // Find brand name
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
      print('Error loading products data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = _products
          .where((p) =>
      p.name.toLowerCase().contains(query.toLowerCase()) ||
          (p.category ?? '').toLowerCase().contains(query.toLowerCase()) ||
          (p.brand ?? '').toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  // ── Add / Edit modal ──────────────────────────────────────────
  void _showModal({Product? product}) {
    final isEditing = product != null;
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final priceCtrl = TextEditingController(
        text: product != null ? product.price.toString() : '');
    final stockCtrl = TextEditingController(
        text: product != null ? product.stock.toString() : '');
    int selectedCategoryId = product?.categoryId ?? 0;
    int selectedBrandId = product?.brandId ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            isEditing ? 'Edit Product' : 'Add New Product',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(
                            isEditing
                                ? 'Update product details'
                                : 'Fill in the details below',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500)),
                      ],
                    ),
                    IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 16),
                _label('Product Name'),
                _textField(nameCtrl, 'e.g. iPhone 15'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Category'),
                          _dropdownId(
                            value: selectedCategoryId == 0
                                ? null
                                : selectedCategoryId,
                            hint: 'Select Category',
                            items: _categories
                                .map((c) => DropdownMenuItem(
                                value: c.id, child: Text(c.name)))
                                .toList(),
                            onChanged: (v) =>
                                setModal(() => selectedCategoryId = v ?? 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Brand'),
                          _dropdownId(
                            value: selectedBrandId == 0
                                ? null
                                : selectedBrandId,
                            hint: 'Select Brand',
                            items: _brands
                                .map((b) => DropdownMenuItem(
                                value: b.id, child: Text(b.name)))
                                .toList(),
                            onChanged: (v) =>
                                setModal(() => selectedBrandId = v ?? 0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Price (\$)'),
                          _textField(priceCtrl, '0.00',
                              type: TextInputType.number),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Stock'),
                          _textField(stockCtrl, '0',
                              type: TextInputType.number),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('Please enter a product name')),
                        );
                        return;
                      }
                      if (selectedCategoryId == 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('Please select a category')),
                        );
                        return;
                      }
                      if (selectedBrandId == 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('Please select a brand')),
                        );
                        return;
                      }

                      final p = Product(
                        id: product?.id ?? 0,
                        name: nameCtrl.text,
                        categoryId: selectedCategoryId,
                        brandId: selectedBrandId,
                        price: double.tryParse(priceCtrl.text) ?? 0,
                        stock: int.tryParse(stockCtrl.text) ?? 0,
                      );

                      try {
                        Product? result;
                        if (isEditing) {
                          result = await _productService.updateProduct(p);
                        } else {
                          result = await _productService.addProduct(p);
                        }

                        if (ctx.mounted) {
                          if (result != null) {
                            Navigator.pop(ctx);
                            _loadAll();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEditing 
                                    ? 'Product updated successfully' 
                                    : 'Product added successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to save product. Check backend connection.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFe8f4fd),
                      foregroundColor: const Color(0xFF1a73e8),
                      elevation: 0,
                      padding:
                      const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check, size: 18),
                        const SizedBox(width: 6),
                        Text(
                            isEditing
                                ? 'Update Product'
                                : 'Save Product',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text(
            'Are you sure you want to delete this product?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ??
        false;
    if (confirm) {
      await _productService.deleteProduct(id);
      _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      drawer: const AppDrawer(
          userRole: 'ADMIN',
          userEmail: 'admin@pos.com',
          currentRoute: '/products'),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text('Products Inventory',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87)),
        actions: [
          IconButton(
            onPressed: () => _showModal(),
            icon: const Icon(Icons.add_circle, color: Color(0xFF1a73e8)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_showAlert) _buildAlertBanner(),
              _buildStatsRow(),
              const SizedBox(height: 12),
              _buildSearchBar(),
              const SizedBox(height: 12),
              _filtered.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      const Text('No products found.',
                          style: TextStyle(
                              color: Colors.grey)),
                    ],
                  ),
                ),
              )
                  : ListView.separated(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                itemCount: _filtered.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (ctx, i) =>
                    _buildProductCard(_filtered[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFfff5f5),
        borderRadius: BorderRadius.circular(14),
        border: const Border(
            left: BorderSide(color: Color(0xFFe53935), width: 5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFe53935), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Low Stock Warning — ${_lowStock.length} product(s) running low!',
                    style: const TextStyle(
                        color: Color(0xFFb71c1c),
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _lowStock
                      .map((p) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFfce4ec),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${p.name} (${p.stock} left)',
                        style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFc62828),
                            fontWeight: FontWeight.w600)),
                  ))
                      .toList(),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close,
                color: Color(0xFFe53935), size: 18),
            onPressed: () => setState(() => _alertDismissed = true),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Total Products',
            value: '$_totalProducts',
            icon: Icons.inventory_2_outlined,
            titleColor: const Color(0xFF1a73e8),
            valueColor: const Color(0xFF0d47a1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: 'Out of Stock',
            value: '$_outOfStock',
            icon: Icons.warning_amber_outlined,
            titleColor: const Color(0xFFf57f17),
            valueColor: const Color(0xFFe65100),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color titleColor,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: titleColor)),
              Icon(icon, color: titleColor, size: 16),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: valueColor)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchCtrl,
      onChanged: _onSearch,
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final isLowStock = product.stock > 0 && product.stock < 3;
    final isOutOfStock = product.stock == 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFe8f4fd),
            child: Text(product.name[0].toUpperCase()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                    '${product.category} · ${product.brand}',
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500)),
                Text('\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2e7d32))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(isOutOfStock ? 'Out of Stock' : '${product.stock} in stock',
                  style: TextStyle(
                      fontSize: 10,
                      color: isOutOfStock ? Colors.red : Colors.green)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                    onPressed: () => _showModal(product: product),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    onPressed: () => _delete(product.id),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text.toUpperCase(),
        style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade500)),
  );

  Widget _textField(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFf1f5f9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      );

  Widget _dropdownId({
    required int? value,
    required String hint,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) =>
      DropdownButtonFormField<int>(
        value: value,
        hint: Text(hint),
        onChanged: onChanged,
        items: items,
        decoration: const InputDecoration(
          filled: true,
          fillColor: Color(0xFFf1f5f9),
          border: OutlineInputBorder(borderSide: BorderSide.none),
        ),
      );
}
