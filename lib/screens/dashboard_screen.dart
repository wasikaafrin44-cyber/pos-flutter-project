import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';
import '../widgets/app_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardService _service = DashboardService();
  DashboardSummary? _summary;
  bool _isLoading = true;

  final String _userRole = 'ADMIN';
  final String _userEmail = 'admin@pos.com';

  final String today = DateFormat('EEEE, MMMM d, y').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _service.loadDashboardData();
    setState(() {
      _summary = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff1f3f6), // Slightly darker light gray for contrast
      drawer: AppDrawer(
        userRole: _userRole,
        userEmail: _userEmail,
        currentRoute: '/dashboard',
      ),
      appBar: AppBar(
        backgroundColor: Colors.tealAccent,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.notes, color: Colors.blueAccent),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Overview',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 18)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFf1f5f9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(today,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Store Summary',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1e293b))),
                    const SizedBox(height: 20),
                    _buildKpiGrid(),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Recent Orders',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/sales/list'),
                          child: const Text('View All', style: TextStyle(fontSize: 13, color: Colors.blueAccent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRecentSalesList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildKpiGrid() {
    final s = _summary;
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.1,
      children: [
        _kpiCard(
          'Total Revenue',
          '\$${(s?.totalSalesToday ?? 0).toStringAsFixed(2)}',
          Icons.payments_outlined,
          const Color(0xffb61111),
        ),
        _kpiCard(
          'Categories',
          '${s?.productTypesCount ?? 0}',
          Icons.category_outlined,
          const Color(0xFF10b981),
        ),
        _kpiCard(
          'Low Stock',
          '${s?.lowStockAlertCount ?? 0}',
          Icons.inventory_2_outlined,
          const Color(0xFFf59e0b),
        ),
        _kpiCard(
          'New Customers',
          '${s?.customersPurchasedToday ?? 0}',
          Icons.group_outlined,
          const Color(0xff510202),
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, // Solid white background
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1e293b))),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildRecentSalesList() {
    final sales = _summary?.recentSales ?? [];
    if (sales.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade200),
            const SizedBox(height: 12),
            const Text('No sales yet today', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sales.length,
      separatorBuilder: (c, i) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _saleListItem(sales[index]),
    );
  }

  Widget _saleListItem(RecentSale sale) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, // Solid white background
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFf8fafc), borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.receipt_long_outlined, color: Colors.blueAccent, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sale.customerName.isEmpty ? 'Walk-in' : sale.customerName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                Text('#ORD-${sale.id}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${sale.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1e293b), fontSize: 16)),
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: sale.status == 'Completed' ? const Color(0xFFecfdf5) : const Color(0xFFfffbeb),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(sale.status,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: sale.status == 'Completed' ? const Color(0xFF10b981) : const Color(0xFFf59e0b))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
