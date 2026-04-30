import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/purchase_model.dart';
import '../services/purchase_service.dart';
import '../widgets/app_drawer.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _service = PurchaseService();

  List<Purchase> _purchases = [];
  List<Purchase> _filtered = [];
  List<SupplierOption> _suppliers = [];
  List<ProductOption> _products = [];
  bool _loading = false;
  String _searchQuery = '';
  String _statusFilter = 'All';

  static const _statusFilters = ['All', 'Received', 'Pending', 'Ordered'];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  // ── DATA ───────────────────────────────────────────────────────────────────

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _service.getAllPurchases(),
        _service.getSuppliers(),
        _service.getProducts(),
      ]);
      setState(() {
        _purchases = results[0] as List<Purchase>;
        _suppliers = results[1] as List<SupplierOption>;
        _products = results[2] as List<ProductOption>;
        _applyFilters();
      });
    } catch (e) {
      _showError('Failed to load data: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    var list = List<Purchase>.from(_purchases);

    if (_statusFilter != 'All') {
      list = list.where((p) => p.status == _statusFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((p) {
        final name = _supplierName(p.supplierId).toLowerCase();
        return name.contains(q) ||
            p.status.toLowerCase().contains(q) ||
            p.date.contains(q);
      }).toList();
    }

    setState(() {
      _filtered = list;
    });
  }

  String _supplierName(int? supplierId) {
    if (supplierId == null) return 'Unknown Supplier';
    try {
      return _suppliers.firstWhere((s) => s.id == supplierId).name;
    } catch (_) {
      return 'Supplier #$supplierId';
    }
  }

  // ── ACTIONS ────────────────────────────────────────────────────────────────

  Future<void> _delete(Purchase p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Purchase'),
        content: Text('Delete this purchase record from ${_supplierName(p.supplierId)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _service.deletePurchase(p.id!);
      _showSuccess('Purchase deleted');
      _loadAll();
    } catch (e) {
      _showError('Delete failed: $e');
    }
  }

  void _openAddForm() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _NewPurchaseDialog(
        suppliers: _suppliers,
        products: _products,
        onFinalize: (purchase) async {
          try {
            await _service.createPurchase(purchase);
            _showSuccess('Purchase saved successfully');
            _loadAll();
          } catch (e) {
            _showError('Failed to save purchase: $e');
          }
        },
      ),
    );
  }

  void _openDetail(Purchase p) {
    showDialog(
      context: context,
      builder: (_) => _PurchaseDetailDialog(
        purchase: p,
        supplierName: _supplierName(p.supplierId),
      ),
    );
  }

  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: Colors.green.shade600,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(16),
  ));

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: Colors.red.shade600,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(16),
  ));

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      drawer: const AppDrawer(userRole: 'ADMIN', userEmail: 'admin@pos.com', currentRoute: '/purchases'),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.notes, color: Color(0xFF4f46e5)), onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: const Text('Inventory Purchases', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 18)),
        actions: [
          IconButton(onPressed: _loadAll, icon: const Icon(Icons.refresh, color: Colors.black54)),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSummary(),
          _buildToolbar(),
          Expanded(child: _buildContent()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        backgroundColor: const Color(0xFF4f46e5),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Purchase', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSummary() {
    final total = _purchases.fold(0.0, (s, p) => s + p.totalAmount);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          _SummaryCard(label: 'Total Orders', value: _purchases.length.toString(), icon: Icons.shopping_cart_outlined, color: Colors.blue),
          const SizedBox(width: 12),
          _SummaryCard(label: 'Expenditure', value: '৳${total.toStringAsFixed(0)}', icon: Icons.payments_outlined, color: Colors.purple),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (v) { _searchQuery = v; _applyFilters(); },
              decoration: InputDecoration(
                hintText: 'Search by supplier or date...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _statusFilter,
                style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500),
                items: _statusFilters.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) { setState(() { _statusFilter = v!; _applyFilters(); }); },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_filtered.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('No purchase records found.', style: TextStyle(color: Colors.grey)),
        ]),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: _filtered.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _PurchaseCard(
        purchase: _filtered[index],
        supplierName: _supplierName(_filtered[index].supplierId),
        onTap: () => _openDetail(_filtered[index]),
        onDelete: () => _delete(_filtered[index]),
      ),
    );
  }
}

// ── SHARED COMPONENTS ────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  final Purchase purchase;
  final String supplierName;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PurchaseCard({required this.purchase, required this.supplierName, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final statusColor = purchase.status == 'Received' ? Colors.green : (purchase.status == 'Pending' ? Colors.orange : Colors.blue);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(supplierName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                            const SizedBox(height: 4),
                            Text('Date: ${purchase.date}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(purchase.status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Items', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                          Text('${purchase.items.length} product(s)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Total Amount', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                          Text('৳${purchase.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF4f46e5))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16))),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(onPressed: onTap, icon: const Icon(Icons.visibility_outlined, size: 18), label: const Text('Details')),
                  const SizedBox(width: 8),
                  IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: onDelete),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── THE NEW PURCHASE FORM DIALOG ─────────────────────────────────────────────

class _NewPurchaseDialog extends StatefulWidget {
  final List<SupplierOption> suppliers;
  final List<ProductOption> products;
  final Future<void> Function(Purchase) onFinalize;

  const _NewPurchaseDialog({required this.suppliers, required this.products, required this.onFinalize});

  @override
  State<_NewPurchaseDialog> createState() => _NewPurchaseDialogState();
}

class _NewPurchaseDialogState extends State<_NewPurchaseDialog> {
  final _formKey = GlobalKey<FormState>();
  SupplierOption? _supplier;
  String _status = 'Pending';
  final List<_ItemEntry> _entries = [_ItemEntry()];
  bool _saving = false;

  void _addEntry() => setState(() => _entries.add(_ItemEntry()));
  void _removeEntry(int i) { if (_entries.length > 1) setState(() => _entries.removeAt(i)); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_supplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a supplier')));
      return;
    }
    for (var e in _entries) {
      if (e.product == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a product for all items')));
        return;
      }
    }

    setState(() => _saving = true);
    final p = Purchase(
      supplierId: _supplier!.id,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      totalAmount: _entries.fold<double>(0.0, (s, e) => s + e.subtotal),
      status: _status,
      items: _entries.map((e) => PurchaseItem(
        productId: e.product!.id,
        productName: e.product!.name,
        quantity: e.quantity,
        purchasePrice: e.price,
      )).toList(),
    );
    try {
      await widget.onFinalize(p);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double grandTotal = _entries.fold<double>(0.0, (s, e) => s + e.subtotal);

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text('New Purchase', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<SupplierOption>(
                        value: _supplier,
                        hint: const Text('Select Supplier'),
                        decoration: const InputDecoration(labelText: 'Supplier', isDense: true, border: OutlineInputBorder()),
                        items: widget.suppliers.map((s) => DropdownMenuItem(value: s, child: Text(s.name, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (v) => setState(() => _supplier = v),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                        items: ['Received', 'Pending', 'Ordered'].map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (v) => setState(() => _status = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    TextButton.icon(onPressed: _addEntry, icon: const Icon(Icons.add_circle_outline), label: const Text('Add Product')),
                  ],
                ),
                const Divider(),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _entries.length,
                    itemBuilder: (ctx, i) => _ItemRowWidget(
                      key: ValueKey(_entries[i].key),
                      entry: _entries[i],
                      products: widget.products,
                      onRemove: () => _removeEntry(i),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ),
                const Divider(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Payable', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          Text('৳${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4f46e5))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    _saving 
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          height: 50,
                          child: FilledButton(
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF4f46e5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Save Record', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemEntry {
  final String key = UniqueKey().toString();
  ProductOption? product;
  int quantity = 1;
  double price = 0.0;
  double get subtotal => quantity * price;
}

class _ItemRowWidget extends StatefulWidget {
  final _ItemEntry entry;
  final List<ProductOption> products;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ItemRowWidget({super.key, required this.entry, required this.products, required this.onRemove, required this.onChanged});

  @override
  State<_ItemRowWidget> createState() => _ItemRowWidgetState();
}

class _ItemRowWidgetState extends State<_ItemRowWidget> {
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(text: widget.entry.quantity.toString());
    _priceCtrl = TextEditingController(text: widget.entry.price.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<ProductOption>(
                    isExpanded: true,
                    value: widget.entry.product,
                    hint: const Text('Select Product'),
                    decoration: const InputDecoration(isDense: true, labelText: 'Product', border: OutlineInputBorder()),
                    items: widget.products.map((p) => DropdownMenuItem(value: p, child: Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (p) {
                      setState(() {
                        widget.entry.product = p;
                        if (p != null) {
                          widget.entry.price = p.price;
                          _priceCtrl.text = p.price.toStringAsFixed(2);
                        }
                      });
                      widget.onChanged();
                    },
                  ),
                ),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22), onPressed: widget.onRemove),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyCtrl,
                    decoration: const InputDecoration(labelText: 'Quantity', isDense: true, border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    onChanged: (v) { widget.entry.quantity = int.tryParse(v) ?? 0; widget.onChanged(); },
                    validator: (v) => (v == null || (int.tryParse(v) ?? 0) <= 0) ? '!' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    decoration: const InputDecoration(labelText: 'Price', isDense: true, border: OutlineInputBorder()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) { widget.entry.price = double.tryParse(v) ?? 0.0; widget.onChanged(); },
                    validator: (v) => (v == null || (double.tryParse(v) ?? 0) <= 0) ? '!' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Subtotal', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                    Text('৳${widget.entry.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseDetailDialog extends StatelessWidget {
  final Purchase purchase;
  final String supplierName;
  const _PurchaseDetailDialog({required this.purchase, required this.supplierName});
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Purchase Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              _infoRow('Supplier', supplierName),
              _infoRow('Date', purchase.date),
              _infoRow('Status', purchase.status),
              const SizedBox(height: 16),
              const Text('Items Purchased', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 250),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: purchase.items.length,
                  itemBuilder: (ctx, i) {
                    final it = purchase.items[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(it.productName, style: const TextStyle(fontSize: 13))),
                          Text('${it.quantity} x ৳${it.purchasePrice.toStringAsFixed(2)}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          const SizedBox(width: 12),
                          Text('৳${it.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('৳${purchase.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF4f46e5))),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
            ],
          ),
        ),
      ),
    );
  }
  Widget _infoRow(String label, String value) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [SizedBox(width: 80, child: Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12))), Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))]));
}
