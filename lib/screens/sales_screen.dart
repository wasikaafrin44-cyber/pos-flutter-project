import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/customer_model.dart';
import '../models/category_model.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../services/customer_service.dart';
import '../services/category_service.dart';
import '../widgets/app_drawer.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, required this.quantity});
}

enum PaymentType { cash, mobile }

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final ProductService _productService = ProductService();
  final OrderService _orderService = OrderService();
  final CustomerService _customerService = CustomerService();
  final CategoryService _categoryService = CategoryService();

  List<Product> _products = [];
  List<Product> _filtered = [];
  List<Customer> _customers = [];
  List<CartItem> _cart = [];
  final Map<int, int> _cartQuantities = {};

  final _searchCtrl = TextEditingController();
  final _mobileNumberCtrl = TextEditingController();

  Customer? _selectedCustomer;
  PaymentType _paymentType = PaymentType.cash;
  String _selectedMobileProvider = '';
  double _discountPercent = 0;
  bool _isLoading = true;
  bool _isCheckingOut = false;

  double get _subtotal => _cart.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  double get _discountAmount => (_subtotal * _discountPercent / 100);
  double get _tax => (_subtotal - _discountAmount) * 0.05;
  double get _total => _subtotal - _discountAmount + _tax;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _productService.getProducts(),
        _customerService.getCustomers(),
        _categoryService.getCategories(),
      ]);
      if (mounted) {
        setState(() {
          _products = results[0] as List<Product>;
          _filtered = _products;
          _customers = results[1] as List<Customer>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = _products
          .where((p) => p.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  void _addToCart(Product product) {
    if (product.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} is out of stock')),
      );
      return;
    }
    setState(() {
      final idx = _cart.indexWhere((i) => i.product.id == product.id);
      if (idx != -1) {
        if (_cart[idx].quantity < product.stock) {
          _cart[idx].quantity++;
          _cartQuantities[product.id] = _cart[idx].quantity;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Not enough stock for ${product.name}')),
          );
        }
      } else {
        _cart.add(CartItem(product: product, quantity: 1));
        _cartQuantities[product.id] = 1;
      }
    });
  }

  void _updateQuantity(int productId, int delta) {
    setState(() {
      final idx = _cart.indexWhere((i) => i.product.id == productId);
      if (idx != -1) {
        final newQty = _cart[idx].quantity + delta;
        if (newQty <= 0) {
          _cart.removeAt(idx);
          _cartQuantities.remove(productId);
        } else if (newQty <= _cart[idx].product.stock) {
          _cart[idx].quantity = newQty;
          _cartQuantities[productId] = newQty;
        }
      }
    });
  }

  void _showCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cart Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('${_cart.length} unique items', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _cart.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade200),
                            const Text('Your cart is empty', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: _cart.length,
                        separatorBuilder: (c, i) => Divider(color: Colors.grey.shade100, height: 1),
                        itemBuilder: (ctx, i) {
                          final item = _cart[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                                  child: const Icon(Icons.inventory_2, color: Colors.blue),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      Text('\$${item.product.price.toStringAsFixed(2)} each', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    _qtyBtn(Icons.remove, () {
                                      _updateQuantity(item.product.id, -1);
                                      setSheetState(() {});
                                    }),
                                    SizedBox(width: 35, child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)))),
                                    _qtyBtn(Icons.add, () {
                                      _updateQuantity(item.product.id, 1);
                                      setSheetState(() {});
                                    }),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    _summaryRowUI('Subtotal', '\$${_subtotal.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    _summaryRowUI('Tax (5%)', '\$${_tax.toStringAsFixed(2)}'),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
                    _summaryRowUI('Total Amount', '\$${_total.toStringAsFixed(2)}', isTotal: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _cart.isEmpty ? null : () {
                    Navigator.pop(ctx);
                    _showPaymentOptions();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1a73e8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: const Text('Proceed to Checkout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16),
      ),
    );
  }

  Widget _summaryRowUI(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: isTotal ? 22 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.bold, color: isTotal ? const Color(0xFF1a73e8) : Colors.black)),
      ],
    );
  }

  void _showPaymentOptions() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Select Payment Mode', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _paymentTile(Icons.money, 'Cash Payment', 'Receive physical cash', Colors.green, () {
              setState(() => _paymentType = PaymentType.cash);
              Navigator.pop(ctx);
              _checkout();
            }),
            const SizedBox(height: 12),
            _paymentTile(Icons.phone_android, 'Mobile Banking', 'bKash, Nagad, Rocket', Colors.pink, () {
              setState(() {
                _paymentType = PaymentType.mobile;
                _selectedMobileProvider = '';
                _mobileNumberCtrl.clear();
              });
              Navigator.pop(ctx);
              _showMobilePaymentDialog();
            }),
          ],
        ),
      ),
    );
  }

  Widget _paymentTile(IconData icon, String title, String sub, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade200)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }

  void _showMobilePaymentDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: const Text('Mobile Payment', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select your provider', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _operatorIcon(setStateDialog, 'bkash', 'bKash', const Color(0xFFD12053)),
                  _operatorIcon(setStateDialog, 'nagad', 'Nagad', const Color(0xFFF7941D)),
                  _operatorIcon(setStateDialog, 'rocket', 'Rocket', const Color(0xFF8C3494)),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _mobileNumberCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Transaction Number',
                  hintText: '01XXXXXXXXX',
                  prefixIcon: const Icon(Icons.phone_iphone),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
                onChanged: (_) => setStateDialog(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: _selectedMobileProvider.isEmpty || _mobileNumberCtrl.text.length < 11
                  ? null
                  : () {
                      Navigator.pop(ctx);
                      _checkout();
                    },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a73e8), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Confirm Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _operatorIcon(StateSetter setStateDialog, String id, String label, Color color) {
    bool isSelected = _selectedMobileProvider == id;
    return GestureDetector(
      onTap: () => setStateDialog(() => _selectedMobileProvider = id),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? color : Colors.white,
              border: Border.all(color: isSelected ? color : Colors.grey.shade200, width: 2),
              borderRadius: BorderRadius.circular(15),
              boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
            ),
            child: Icon(Icons.account_balance_wallet, color: isSelected ? Colors.white : color),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? color : Colors.black87)),
        ],
      ),
    );
  }

  Future<void> _checkout() async {
    setState(() => _isCheckingOut = true);
    final String paymentMethodLabel = _paymentType == PaymentType.mobile 
        ? 'MOBILE (${_selectedMobileProvider.toUpperCase()})' 
        : 'CASH';
        
    final order = Order(
      id: 0,
      customerName: _selectedCustomer?.name ?? 'Walk-in',
      customerId: _selectedCustomer?.id,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      status: 'Completed',
      subtotal: _subtotal,
      discount: _discountAmount,
      tax: _tax,
      finalTotal: _total,
      total: _total,
      paymentMethod: paymentMethodLabel,
      items: _cart.map((i) => OrderItem(
        productId: i.product.id, productName: i.product.name, quantity: i.quantity, price: i.product.price,
      )).toList(),
    );

    try {
      final saved = await _orderService.createOrder(order);
      if (mounted) {
        setState(() {
          _isCheckingOut = false;
          _cart.clear();
          _cartQuantities.clear();
        });
        _showInvoiceDialog(saved ?? order);
      }
    } catch (e) {
      setState(() => _isCheckingOut = false);
    }
  }

  void _showInvoiceDialog(Order order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Order Confirmed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Invoice #ORD-${order.id}', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    _invoiceRow('Customer', order.customerName),
                    _invoiceRow('Payment', order.paymentMethod),
                    const Divider(height: 24),
                    _invoiceRow('Total Amount', '\$${order.finalTotal.toStringAsFixed(2)}', isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _generateReceipt(order),
                          icon: const Icon(Icons.picture_as_pdf, size: 18),
                          label: const Text('Receipt'),
                          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a73e8), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: const Text('Next Sale'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx); // Close dialog
                        Navigator.pushReplacementNamed(context, '/dashboard'); // Go to dashboard
                      },
                      icon: const Icon(Icons.dashboard_outlined, size: 18),
                      label: const Text('Back to Dashboard'),
                      style: TextButton.styleFrom(foregroundColor: Colors.blueGrey),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _invoiceRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(val, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, fontSize: isBold ? 16 : 13)),
        ],
      ),
    );
  }

  Future<void> _generateReceipt(Order order) async {
    final pdf = pw.Document();
    
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      margin: const pw.EdgeInsets.all(10),
      build: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(child: pw.Text('POINT OF SALES', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16))),
          pw.Center(child: pw.Text('Your Professional Shop Title', style: const pw.TextStyle(fontSize: 10))),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 1),
          pw.Text('Invoice: #ORD-${order.id}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Date: ${order.date}'),
          pw.Text('Customer: ${order.customerName}'),
          pw.Text('Payment: ${order.paymentMethod}'),
          pw.Divider(thickness: 1),
          pw.SizedBox(height: 5),
          ...order.items.map((it) => pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(child: pw.Text('${it.productName} x${it.quantity}', style: const pw.TextStyle(fontSize: 10))),
                pw.Text('\$${(it.price * it.quantity).toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 10)),
              ],
            )
          )),
          pw.SizedBox(height: 5),
          pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('TOTAL AMOUNT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.Text('\$${order.finalTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Center(child: pw.Text('Thank you for shopping with us!', style: const pw.TextStyle(fontSize: 8))),
          pw.Center(child: pw.Text('Please visit again', style: const pw.TextStyle(fontSize: 8))),
        ],
      ),
    ));
    await Printing.layoutPdf(onLayout: (format) => pdf.save(), name: 'POS_Invoice_${order.id}.pdf');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      appBar: AppBar(
        title: const Text('POS Terminal', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: false,
      ),
      drawer: const AppDrawer(userRole: 'ADMIN', userEmail: 'admin@pos.com', currentRoute: '/sales/new'),
      body: Column(
        children: [
          _buildTopSelectionArea(),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _buildProductGrid(),
          ),
          if (_cart.isNotEmpty) _buildBottomActionPanel(),
        ],
      ),
    );
  }

  Widget _buildTopSelectionArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
      child: Column(
        children: [
          DropdownButtonFormField<Customer>(
            value: _selectedCustomer,
            hint: const Text('Select Customer (Optional)'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Walk-in Customer')),
              ..._customers.map((c) => DropdownMenuItem(value: c, child: Text(c.name))),
            ],
            onChanged: (val) => setState(() => _selectedCustomer = val),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFf1f5f9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              prefixIcon: const Icon(Icons.person_outline, size: 20),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Search product name...',
              filled: true,
              fillColor: const Color(0xFFf1f5f9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        childAspectRatio: 0.82, 
        crossAxisSpacing: 14, 
        mainAxisSpacing: 14,
      ),
      itemCount: _filtered.length,
      itemBuilder: (ctx, i) {
        final p = _filtered[i];
        final qty = _cartQuantities[p.id] ?? 0;
        final bool isInCart = qty > 0;
        
        return GestureDetector(
          onTap: () => _addToCart(p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isInCart ? const Color(0xFF1a73e8) : Colors.transparent, width: 2),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFf8fafc), borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.inventory_2_outlined, size: 30, color: Color(0xFF1a73e8)),
                      ),
                      const SizedBox(height: 10),
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF2e7d32), fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('${p.stock} units left', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                    ],
                  ),
                ),
                if (isInCart)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Color(0xFF1a73e8), shape: BoxShape.circle),
                      child: Text('$qty', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomActionPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _showCartSheet,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 14, color: Color(0xFF1a73e8)),
                    const SizedBox(width: 4),
                    Text('${_cart.length} Items Selected', style: const TextStyle(color: Color(0xFF1a73e8), fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                Text('\$${_total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _showCartSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a73e8), 
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                elevation: 0,
              ),
              child: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
