import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String _selectedRole = '';
  String _errorMessage = '';

  final List<Map<String, dynamic>> _roles = [
    {
      'role': 'ADMIN',
      'label': 'Admin',
      'icon': Icons.shield_outlined,
      'color': Color(0xFF1a73e8),
      'bg': Colors.purple,
      'desc': 'Full access',
    },
    {
      'role': 'MANAGER',
      'label': 'Manager',
      'icon': Icons.manage_accounts_outlined,
      'color': Color(0xFF2e7d32),
      'bg': Colors.greenAccent,
      'desc': 'No employees',
    },
    {
      'role': 'CASHIER',
      'label': 'Cashier',
      'icon': Icons.point_of_sale_outlined,
      'color': Color(0xFF7b1fa2),
      'bg': Colors.deepOrangeAccent,
      'desc': 'Sales only',
    },
  ];

  void _selectRole(Map<String, dynamic> role) {
    setState(() {
      _selectedRole = role['role'];
      _errorMessage = '';
    });
  }

  void _login() {
    setState(() => _errorMessage = '');

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Email and password are required.');
      return;
    }

    setState(() => _isLoading = true);

    // Simulate loading then navigate
    Future.delayed(const Duration(seconds: 1), () {
      setState(() => _isLoading = false);
      // Navigate to dashboard
      Navigator.pushReplacementNamed(context, '/dashboard');
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      body: isWide ? _buildWideLayout() : _buildNarrowLayout(),
    );
  }

  // ── Wide layout (tablet/desktop) ─────────────────────────────
  Widget _buildWideLayout() {
    return Row(
      children: [
        // Left panel
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.greenAccent, Color(0xFF1e3a5f), Color(0xFF0f172a)],
              ),
            ),
            child: _buildLeftPanel(),
          ),
        ),
        // Right panel
        Expanded(
          flex: 5,
          child: Container(
            color: const Color(0xFFf8fafc),
            child: Center(child: _buildLoginCard()),
          ),
        ),
      ],
    );
  }

  // ── Narrow layout (phone) ─────────────────────────────────────
  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Mini brand header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0f172a), Color(0xFF1e3a5f)],
              ),
            ),
            child: Column(
              children: const [
                Icon(Icons.storefront, color: Colors.greenAccent, size: 44),
                SizedBox(height: 8),
                Text('Point Of Sales',
                    style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                Text('Admin Panel',
                    style: TextStyle(color: Colors.white60, fontSize: 13)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildLoginCard(),
          ),
        ],
      ),
    );
  }

  // ── Left info panel ───────────────────────────────────────────
  Widget _buildLeftPanel() {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.storefront,
                color: Colors.white, size: 34),
          ),
          const SizedBox(height: 24),
          const Text('Point Of Sales',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Admin Panel',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6), fontSize: 15)),
          const SizedBox(height: 48),

          // Feature cards
          _buildFeatureItem(
              Icons.bolt, 'Fast Checkout', 'Process sales in seconds',
              const Color(0xFF6366f1)),
          const SizedBox(height: 16),
          _buildFeatureItem(
              Icons.show_chart, 'Real-time Reports', 'Track sales & inventory live',
              const Color(0xFF10b981)),
          const SizedBox(height: 16),
          _buildFeatureItem(
              Icons.verified_user_outlined, 'Role-based Access',
              'Admin, Manager & Cashier', const Color(0xFFf59e0b)),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
      IconData icon, String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              Text(subtitle,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.5), fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Login card ────────────────────────────────────────────────
  Widget _buildLoginCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Card(
        elevation: 8,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome back!',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Sign in to your account to continue',
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 13)),
              const SizedBox(height: 24),

              // Role selector
              Text('Select Role',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                      letterSpacing: 1)),
              const SizedBox(height: 10),
              Row(
                children: _roles
                    .map((r) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: r == _roles.last ? 0 : 8),
                    child: _buildRoleCard(r),
                  ),
                ))
                    .toList(),
              ),
              const SizedBox(height: 24),

              // Email field
              Text('Email',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                      letterSpacing: 1)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  prefixIcon: Icon(Icons.email_outlined,
                      color: Colors.red),
                  filled: true,
                  fillColor: const Color(0xFFf1f5f9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFF1a73e8), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password field
              Text('Password',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                      letterSpacing: 1)),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Enter your password',
                  prefixIcon: Icon(Icons.lock_outlined,
                      color: Colors.orange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey.shade400,
                    ),
                    onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFf1f5f9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFF1a73e8), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFfce4ec),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Color(0xFFc62828), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage,
                            style: const TextStyle(
                                color: Color(0xFFc62828),
                                fontSize: 13)),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 8),

              // Login button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4f46e5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login, size: 18),
                      SizedBox(width: 8),
                      Text('Sign In',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Role card ─────────────────────────────────────────────────
  Widget _buildRoleCard(Map<String, dynamic> role) {
    final isSelected = _selectedRole == role['role'];
    return GestureDetector(
      onTap: () => _selectRole(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? role['bg'] : const Color(0xFFf8fafc),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? role['color'] : const Color(0xFFe2e8f0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(role['icon'],
                color: isSelected ? role['color'] : Colors.grey.shade400,
                size: 22),
            const SizedBox(height: 4),
            Text(role['label'],
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? role['color']
                        : Colors.grey.shade600)),
            Text(role['desc'],
                style: TextStyle(
                    fontSize: 10,
                    color: isSelected
                        ? role['color'].withOpacity(0.7)
                        : Colors.grey.shade400)),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(Icons.check_circle,
                    color: role['color'], size: 14),
              ),
          ],
        ),
      ),
    );
  }
}