import 'package:flutter/material.dart';
import 'package:pos_flutter_project/screens/Stock_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/brands_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/products_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/sales_list_screen.dart';
import 'screens/roles_screen.dart';
import 'screens/employees_screen.dart';
import 'screens/supplier_screen.dart';
import 'screens/purchase_screen.dart';
import 'screens/daily_screen.dart';

void main() => runApp(const PosApp());

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Point Of Sales',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme:
        ColorScheme.fromSeed(seedColor: const Color(0xFF4f46e5)),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/brands': (_) => const BrandsScreen(),
        '/categories': (_) => const CategoriesScreen(),
        '/products': (_) => const ProductsScreen(),
        '/customers': (_) => const CustomersScreen(),
        '/sales/new': (_) => const SalesScreen(),
        '/sales/list': (_) => const SalesListScreen(),
        '/employees': (context) => const EmployeesScreen(),
        '/roles':     (context) => const RolesScreen(),
        '/suppliers': (_) => const SupplierScreen(),
        '/purchases': (_) => const PurchaseScreen(),
        '/reports/daily': (_) => const DailyReportScreen(),
        '/reports/stock': (_) => const StockScreen(),
      },
    );
  }
}
