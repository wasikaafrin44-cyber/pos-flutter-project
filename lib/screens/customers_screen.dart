import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../widgets/app_drawer.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final CustomerService _service = CustomerService();
  List<Customer> _customers = [];
  List<Customer> _filtered = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();

  int get _totalCustomers => _customers.length;
  int get _membershipCount => _customers.where((c) => c.type == 'Membership').length;
  int get _regularCount => _customers.where((c) => c.type == 'Regular').length;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _service.getCustomers();
      if (mounted) {
        setState(() {
          _customers = data;
          _filtered = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = _customers
          .where((c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.email.toLowerCase().contains(query.toLowerCase()) ||
              c.phone.contains(query))
          .toList();
    });
  }

  Color _typeBg(String type) {
    switch (type) {
      case 'Membership': return const Color(0xFFe8f5e9);
      case 'New': return const Color(0xFFfff8e1);
      default: return const Color(0xFFe0f2fe);
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'Membership': return const Color(0xFF2e7d32);
      case 'New': return const Color(0xFFf57f17);
      default: return const Color(0xFF0284c7);
    }
  }

  void _showModal({Customer? customer}) {
    final isEditing = customer != null;
    final nameCtrl = TextEditingController(text: customer?.name ?? '');
    final emailCtrl = TextEditingController(text: customer?.email ?? '');
    final phoneCtrl = TextEditingController(text: customer?.phone ?? '');
    final pointsCtrl = TextEditingController(text: customer?.loyaltyPoints.toString() ?? '0');
    String type = customer?.type ?? 'Regular';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEditing ? 'Edit Customer' : 'Add New Customer', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _textField(nameCtrl, 'Name', icon: Icons.person_outline),
                const SizedBox(height: 12),
                _textField(emailCtrl, 'Email', icon: Icons.email_outlined, type: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _textField(phoneCtrl, 'Phone', icon: Icons.phone_outlined, type: TextInputType.phone),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  onChanged: (v) => setModal(() => type = v ?? 'Regular'),
                  decoration: const InputDecoration(filled: true, fillColor: Color(0xFFf1f5f9), border: OutlineInputBorder(borderSide: BorderSide.none)),
                  items: ['Regular', 'New', 'Membership'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty) return;
                      final c = Customer(
                        id: customer?.id ?? 0,
                        name: nameCtrl.text,
                        email: emailCtrl.text,
                        phone: phoneCtrl.text,
                        type: type,
                        loyaltyPoints: int.tryParse(pointsCtrl.text) ?? 0,
                      );
                      if (isEditing) {
                        await _service.updateCustomer(c);
                      } else {
                        await _service.addCustomer(c);
                      }
                      if (mounted) {
                        Navigator.pop(context);
                        _load();
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a73e8), foregroundColor: Colors.white),
                    child: Text(isEditing ? 'Update' : 'Save'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      drawer: const AppDrawer(userRole: 'ADMIN', userEmail: 'admin@pos.com', currentRoute: '/customers'),
      appBar: AppBar(title: const Text('Customers'), backgroundColor: Colors.white, elevation: 0.5),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _filtered.length,
                itemBuilder: (ctx, i) => _buildCustomerCard(_filtered[i]),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showModal(),
        backgroundColor: const Color(0xFF1a73e8),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCustomerCard(Customer customer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _typeColor(customer.type).withOpacity(0.1),
          child: Text(customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?', style: TextStyle(color: _typeColor(customer.type))),
        ),
        title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${customer.phone}\n${customer.email}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: _typeBg(customer.type), borderRadius: BorderRadius.circular(12)),
          child: Text(customer.type, style: TextStyle(color: _typeColor(customer.type), fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        onTap: () => _showModal(customer: customer),
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String hint, {IconData? icon, TextInputType type = TextInputType.text}) => TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon) : null,
          filled: true,
          fillColor: const Color(0xFFf1f5f9),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      );
}
