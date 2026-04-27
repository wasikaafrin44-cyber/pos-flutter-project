import 'package:flutter/material.dart';

class MenuItem {
  final String label;
  final IconData icon;
  final String? route;
  final List<SubMenuItem>? subItems;

  MenuItem({
    required this.label,
    required this.icon,
    this.route,
    this.subItems,
  });
}

class SubMenuItem {
  final String label;
  final String route;
  SubMenuItem({required this.label, required this.route});
}

class AppDrawer extends StatefulWidget {
  final String userRole;
  final String userEmail;
  final String currentRoute;

  const AppDrawer({
    super.key,
    required this.userRole,
    required this.userEmail,
    required this.currentRoute,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String? _openMenuKey;

  // ── Role-based menu items ─────────────────────────────────────
  List<MenuItem> get menuItems {
    final role = widget.userRole.toUpperCase();

    final full = [
      MenuItem(
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        route: '/dashboard',
      ),
      MenuItem(
        label: 'Inventory',
        icon: Icons.inventory_2_outlined,
        subItems: [
          SubMenuItem(label: 'Products', route: '/products'),
          SubMenuItem(label: 'Categories', route: '/categories'),
          SubMenuItem(label: 'Brands', route: '/brands'),
        ],
      ),
      MenuItem(
        label: 'Sales',
        icon: Icons.shopping_cart_outlined,
        subItems: [
          SubMenuItem(label: 'New Sale', route: '/sales/new'),
          SubMenuItem(label: 'Sales List', route: '/sales/list'),
        ],
      ),
      MenuItem(
        label: 'Customers',
        icon: Icons.people_outline,
        route: '/customers',
      ),
      MenuItem(
        label: 'Employees',
        icon: Icons.badge_outlined,
        subItems: [
          SubMenuItem(label: 'Staff List', route: '/employees'),
          SubMenuItem(label: 'Roles', route: '/roles'),
        ],
      ),
      MenuItem(
        label: 'Reports',
        icon: Icons.bar_chart_outlined,
        subItems: [
          SubMenuItem(label: 'Daily Sales', route: '/reports/daily'),
          SubMenuItem(label: 'Stock Report', route: '/reports/stock'),
        ],
      ),
      MenuItem(
        label: 'Suppliers',
        icon: Icons.local_shipping_outlined,
        route: '/suppliers',
      ),
      MenuItem(
        label: 'Purchases',
        icon: Icons.shopping_bag_outlined,
        route: '/purchases',
      ),
    ];

    if (role == 'ADMIN') return full;
    if (role == 'MANAGER') {
      return full.where((i) => i.label != 'Employees').toList();
    }
    // CASHIER
    return full
        .where((i) => [
      'Dashboard',
      'Inventory',
      'Sales',
      'Customers',
    ].contains(i.label))
        .toList();
  }

  // ── Role helpers ──────────────────────────────────────────────
  Color get roleColor {
    switch (widget.userRole.toUpperCase()) {
      case 'ADMIN':
        return const Color(0xFF1a73e8);
      case 'MANAGER':
        return const Color(0xFF2e7d32);
      default:
        return const Color(0xFF7b1fa2);
    }
  }

  Color get roleBg {
    switch (widget.userRole.toUpperCase()) {
      case 'ADMIN':
        return const Color(0xFFe8f4fd);
      case 'MANAGER':
        return const Color(0xFFe8f5e9);
      default:
        return const Color(0xFFf3e5f5);
    }
  }

  IconData get roleIcon {
    switch (widget.userRole.toUpperCase()) {
      case 'ADMIN':
        return Icons.shield_outlined;
      case 'MANAGER':
        return Icons.manage_accounts_outlined;
      default:
        return Icons.point_of_sale_outlined;
    }
  }

  bool _isSubMenuActive(MenuItem item) {
    if (item.subItems == null) return false;
    return item.subItems!.any((s) => widget.currentRoute == s.route);
  }

  void _navigate(BuildContext context, String route) {
    Navigator.of(context).pop(); // close drawer
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 270,
      backgroundColor: const Color(0xFF0f172a),
      child: SafeArea(
        child: Column(
          children: [
            // ── Brand header ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4f46e5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.storefront,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text('Point Of Sales',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 8),

            // ── Menu items ────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: menuItems.map((item) {
                  if (item.subItems == null) {
                    return _buildNavItem(context, item);
                  } else {
                    return _buildExpandableItem(context, item);
                  }
                }).toList(),
              ),
            ),

            // ── Bottom: role badge + logout ───────────────────
            const Divider(color: Colors.white12, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Role badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: roleBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(roleIcon, color: roleColor, size: 14),
                        const SizedBox(width: 6),
                        Text(widget.userRole,
                            style: TextStyle(
                                color: roleColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('SIGNED IN AS',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 9,
                          letterSpacing: 1)),
                  const SizedBox(height: 2),
                  Text(widget.userEmail,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 12),

                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context)
                            .pushReplacementNamed('/login');
                      },
                      icon: const Icon(Icons.logout, size: 16),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1e293b),
                        foregroundColor: Colors.redAccent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Single nav item ───────────────────────────────────────────
  Widget _buildNavItem(BuildContext context, MenuItem item) {
    final isActive = widget.currentRoute == item.route;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ElevatedButton(
        onPressed: () => _navigate(context, item.route!),
        style: ElevatedButton.styleFrom(
          backgroundColor:
          isActive ? const Color(0xFF4f46e5) : Colors.transparent,
          foregroundColor: isActive ? Colors.white : Colors.white70,
          elevation: isActive ? 2 : 0,
          shadowColor: isActive
              ? const Color(0xFF4f46e5).withOpacity(0.4)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.centerLeft,
        ),
        child: Row(
          children: [
            Icon(item.icon, size: 20),
            const SizedBox(width: 12),
            Text(item.label,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // ── Expandable nav item ───────────────────────────────────────
  Widget _buildExpandableItem(BuildContext context, MenuItem item) {
    final isParentActive = _isSubMenuActive(item);
    final isOpen = _openMenuKey == item.label;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        children: [
          // Parent button
          ElevatedButton(
            onPressed: () {
              setState(() {
                _openMenuKey = isOpen ? null : item.label;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isParentActive
                  ? const Color(0xFF4f46e5).withOpacity(0.15)
                  : Colors.transparent,
              foregroundColor: isParentActive
                  ? const Color(0xFF818cf8)
                  : Colors.white70,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.centerLeft,
            ),
            child: Row(
              children: [
                Icon(item.icon, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(item.label,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                ),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down, size: 18),
                ),
              ],
            ),
          ),

          // Sub-items with animation
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: 16, top: 2),
              child: Column(
                children: item.subItems!.map((sub) {
                  final isSubActive = widget.currentRoute == sub.route;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      children: [
                        // Left border line
                        Container(
                          width: 1,
                          height: 36,
                          color: Colors.white.withOpacity(0.1),
                          margin: const EdgeInsets.only(right: 12),
                        ),
                        // Sub item button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _navigate(context, sub.route),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isSubActive
                                  ? const Color(0xFF4f46e5)
                                  : Colors.transparent,
                              foregroundColor: isSubActive
                                  ? Colors.white
                                  : Colors.white38,
                              elevation: isSubActive ? 1 : 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              alignment: Alignment.centerLeft,
                            ),
                            child: Text(sub.label,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}