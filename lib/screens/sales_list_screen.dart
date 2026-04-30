import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../widgets/app_drawer.dart';

class SalesListScreen extends StatefulWidget {
  const SalesListScreen({super.key});

  @override
  State<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends State<SalesListScreen> {
  final OrderService _service = OrderService();
  List<Order> _orders = [];
  bool _isLoading = true;

  double get _totalRevenue => _orders
      .where((o) => o.status == 'Completed')
      .fold(0, (s, o) => s + o.finalTotal);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await _service.getOrders();
    setState(() {
      _orders = data.reversed.toList();
      _isLoading = false;
    });
  }

  Future<void> _updateStatus(int id, String status) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        title: const Text('Update Status'),
        content:
        Text('Change order status to "$status"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white),
              child: const Text('Confirm')),
        ],
      ),
    ) ??
        false;
    if (confirm) {
      await _service.updateStatus(id, status);
      _load();
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFFe8f5e9);
      case 'Pending':
        return const Color(0xFFfff8e1);
      default:
        return const Color(0xFFfce4ec);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFF2e7d32);
      case 'Pending':
        return const Color(0xFFf57f17);
      default:
        return const Color(0xFFc62828);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      drawer: const AppDrawer(
          userRole: 'ADMIN',
          userEmail: 'admin@pos.com',
          currentRoute: '/sales/list'),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Sales History',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            // Revenue summary
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'Total Orders',
                      '${_orders.length}',
                      Icons.receipt_long,
                      const Color(0xFFe8f4fd),
                      const Color(0xFF1a73e8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _summaryCard(
                      'Total Revenue',
                      '\$${_totalRevenue.toStringAsFixed(2)}',
                      Icons.attach_money,
                      const Color(0xFFe8f5e9),
                      const Color(0xFF2e7d32),
                    ),
                  ),
                ],
              ),
            ),

            // Orders list
            Expanded(
              child: _orders.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long,
                        size: 64,
                        color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text('No sales records found.',
                        style: TextStyle(
                            color: Colors.grey.shade500)),
                  ],
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: _orders.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (ctx, i) =>
                    _buildOrderCard(_orders[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon,
      Color bg, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 10, color: color)),
              Text(value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    String formattedDate = order.date;
    try {
      final dt = DateTime.parse(order.date);
      formattedDate = DateFormat('MMM d, yyyy').format(dt);
    } catch (_) {}

    return Container(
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
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              // Order ID + avatar
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFe8f4fd),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    order.customerName.isNotEmpty
                        ? order.customerName[0].toUpperCase()
                        : 'W',
                    style: const TextStyle(
                        color: Color(0xFF1a73e8),
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Order info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#ORD-${order.id}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a73e8),
                            fontSize: 13)),
                    Text(order.customerName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    Text(formattedDate,
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500)),
                  ],
                ),
              ),

              // Amount + status
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                      '\$${order.finalTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF2e7d32))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _statusBg(order.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(order.status,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _statusColor(order.status))),
                  ),
                ],
              ),
            ],
          ),

          // Cancel button
          if (order.status != 'Cancelled') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _updateStatus(order.id, 'Cancelled'),
                icon: const Icon(Icons.cancel_outlined,
                    size: 14, color: Colors.red),
                label: const Text('Cancel Order',
                    style: TextStyle(
                        color: Colors.red, fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}