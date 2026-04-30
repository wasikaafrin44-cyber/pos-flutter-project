import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../models/role_model.dart';
import '../services/employee_service.dart';
import '../services/role_service.dart';
import '../widgets/app_drawer.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final EmployeeService _employeeService = EmployeeService();
  final RoleService _roleService = RoleService();

  List<EmployeeModel> _employees = [];
  List<RoleModel> _roles = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Role color map
  static const _roleColors = {
    'ADMIN': Color(0xFF6366f1),
    'MANAGER': Color(0xFF10b981),
    'CASHIER': Color(0xFFf59e0b),
    'STAFF': Color(0xFF3b82f6),
  };

  Color _roleColor(String role) =>
      _roleColors[role.toUpperCase()] ?? const Color(0xFF64748b);

  Color _avatarColor(String name) {
    final colors = [
      const Color(0xFF6366f1),
      const Color(0xFF10b981),
      const Color(0xFFf59e0b),
      const Color(0xFFef4444),
      const Color(0xFF8b5cf6),
      const Color(0xFF06b6d4),
      const Color(0xFFec4899),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ── Data ──────────────────────────────────────────────────────
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        _employeeService.getEmployees(),
        _roleService.getRoles(),
      ]);
      setState(() {
        _employees = results[0] as List<EmployeeModel>;
        _roles = results[1] as List<RoleModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteEmployee(int id) async {
    final confirm = await _showConfirmDialog();
    if (!confirm) return;
    try {
      await _employeeService.deleteEmployee(id);
      _showSnackBar('Staff member deleted', isError: false);
      _loadData();
    } catch (e) {
      _showSnackBar('Failed to delete staff member', isError: true);
    }
  }

  // ── Modal ─────────────────────────────────────────────────────
  void _openAddModal() => _showEmployeeModal(null);
  void _openEditModal(EmployeeModel emp) => _showEmployeeModal(emp);

  void _showEmployeeModal(EmployeeModel? employee) {
    final isEditing = employee != null;
    final nameController = TextEditingController(text: employee?.name ?? '');
    final emailController = TextEditingController(text: employee?.email ?? '');
    final outletController =
    TextEditingController(text: employee?.outlet ?? '');
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    String selectedRole = employee?.role ??
        (_roles.isNotEmpty ? _roles.first.name : 'Staff');

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1e293b),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: Colors.white.withOpacity(0.07))),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color:
                            const Color(0xFF4f46e5).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isEditing
                                ? Icons.edit_outlined
                                : Icons.person_add_outlined,
                            color: const Color(0xFF818cf8),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEditing ? 'Edit Member' : 'Add Team Member',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              isEditing
                                  ? 'Update staff details'
                                  : 'Fill in the details below',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.35),
                                  fontSize: 11),
                            ),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: Icon(Icons.close,
                              color: Colors.white.withOpacity(0.35),
                              size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),

                  // Form
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('FULL NAME'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: nameController,
                            hint: 'e.g. John Smith',
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Name is required'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('EMAIL ADDRESS'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: emailController,
                            hint: 'e.g. john@store.com',
                            prefixIcon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Email is required';
                              }
                              if (!v.contains('@')) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('OUTLET / BRANCH'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: outletController,
                            hint: 'e.g. Main Branch',
                            prefixIcon: Icons.store_outlined,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Outlet is required'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('ROLE'),
                          const SizedBox(height: 6),
                          Container(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0f172a),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.08)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _roles
                                    .any((r) => r.name == selectedRole)
                                    ? selectedRole
                                    : (_roles.isNotEmpty
                                    ? _roles.first.name
                                    : null),
                                dropdownColor: const Color(0xFF1e293b),
                                isExpanded: true,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: Colors.white.withOpacity(0.4),
                                    size: 20),
                                items: _roles
                                    .map((role) =>
                                    DropdownMenuItem<String>(
                                      value: role.name,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            margin: const EdgeInsets.only(
                                                right: 10),
                                            decoration: BoxDecoration(
                                              color:
                                              _roleColor(role.name),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          Text(role.name),
                                        ],
                                      ),
                                    ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() => selectedRole = val);
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                if (!formKey.currentState!
                                    .validate()) return;
                                setModalState(() => isSaving = true);
                                try {
                                  final emp = EmployeeModel(
                                    id: employee?.id ?? 0,
                                    name: nameController.text.trim(),
                                    email: emailController.text.trim(),
                                    role: selectedRole,
                                    outlet:
                                    outletController.text.trim(),
                                  );
                                  if (isEditing) {
                                    await _employeeService
                                        .updateEmployee(emp);
                                    _showSnackBar('Member updated',
                                        isError: false);
                                  } else {
                                    await _employeeService
                                        .addEmployee(emp);
                                    _showSnackBar('Member added',
                                        isError: false);
                                  }
                                  if (mounted) Navigator.of(ctx).pop();
                                  _loadData();
                                } catch (e) {
                                  _showSnackBar('Operation failed',
                                      isError: true);
                                  setModalState(
                                          () => isSaving = false);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4f46e5),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: isSaving
                                  ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2))
                                  : Text(
                                isEditing
                                    ? 'Update Member'
                                    : 'Save Member',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white38,
                                padding:
                                const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _buildLabel(String text) => Text(
    text,
    style: TextStyle(
      color: Colors.white.withOpacity(0.35),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.2), fontSize: 13),
          prefixIcon: Icon(prefixIcon,
              color: Colors.white.withOpacity(0.25), size: 18),
          filled: true,
          fillColor: const Color(0xFF0f172a),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            const BorderSide(color: Color(0xFF4f46e5), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      );

  Future<bool> _showConfirmDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Staff Member',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        content: Text(
          'This action cannot be undone. The staff member will be permanently removed.',
          style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 13,
              height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Remove',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(message,
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
      backgroundColor:
      isError ? Colors.redAccent : const Color(0xFF10b981),
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Scaffold ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      drawer: const AppDrawer(
        userRole: 'ADMIN',
        userEmail: 'admin@pos.com',
        currentRoute: '/employees',
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0f172a),
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.notes, color: Colors.white70),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Staff Management',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text('Manage your team members',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _openAddModal,
              icon: const Icon(Icons.person_add_outlined, size: 16),
              label: const Text('Add',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4f46e5),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFF4f46e5)))
          : _errorMessage != null
          ? _buildError()
          : _employees.isEmpty
          ? _buildEmpty()
          : _buildList(),
    );
  }

  // ── List ──────────────────────────────────────────────────────
  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF4f46e5),
      backgroundColor: const Color(0xFF1e293b),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          _buildStatsBar(),
          const SizedBox(height: 14),
          ..._employees.map((emp) => _buildEmployeeCard(emp)),
        ],
      ),
    );
  }

  // ── Stats bar ─────────────────────────────────────────────────
  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Icon(Icons.people_outline,
              color: const Color(0xFF4f46e5), size: 16),
          const SizedBox(width: 8),
          Text(
            '${_employees.length} member${_employees.length != 1 ? 's' : ''}',
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          ..._roles.where((r) {
            return _employees.any((e) => e.role == r.name);
          }).map((r) {
            final count =
                _employees.where((e) => e.role == r.name).length;
            return Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                        color: _roleColor(r.name),
                        shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 5),
                  Text('$count ${r.name}',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Employee Card ─────────────────────────────────────────────
  Widget _buildEmployeeCard(EmployeeModel emp) {
    final avatarColor = _avatarColor(emp.name);
    final roleColor = _roleColor(emp.role);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          // ── Top row: avatar + name + role badge + actions ─────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
            child: Row(
              children: [
                // Initials avatar
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: avatarColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border:
                    Border.all(color: avatarColor.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(
                      _initials(emp.name),
                      style: TextStyle(
                        color: avatarColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name + role badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emp.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: roleColor.withOpacity(0.3)),
                            ),
                            child: Text(
                              emp.role,
                              style: TextStyle(
                                color: roleColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Edit + Delete buttons
                Row(
                  children: [
                    _iconBtn(
                      icon: Icons.edit_outlined,
                      color: const Color(0xFF818cf8),
                      onTap: () => _openEditModal(emp),
                    ),
                    const SizedBox(width: 6),
                    _iconBtn(
                      icon: Icons.delete_outline,
                      color: Colors.redAccent,
                      onTap: () => _deleteEmployee(emp.id),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider
          Divider(
              height: 1,
              color: Colors.white.withOpacity(0.06),
              indent: 14,
              endIndent: 14),

          // ── Bottom: email + outlet + id ───────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
            child: Column(
              children: [
                _infoRow(
                  icon: Icons.mail_outline,
                  label: 'Email',
                  value: emp.email,
                ),
                const SizedBox(height: 8),
                _infoRow(
                  icon: Icons.store_outlined,
                  label: 'Outlet',
                  value: emp.outlet,
                ),
                const SizedBox(height: 8),
                _infoRow(
                  icon: Icons.tag_rounded,
                  label: 'ID',
                  value: '#${emp.id}',
                  valueColor: Colors.white.withOpacity(0.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) =>
      Row(
        children: [
          Icon(icon, size: 14, color: Colors.white.withOpacity(0.22)),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            child: Text(
              label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 11,
                  fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white.withOpacity(0.75),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );

  Widget _iconBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
      );

  // ── Empty ─────────────────────────────────────────────────────
  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1e293b),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.people_outline,
              size: 48, color: Colors.white.withOpacity(0.15)),
        ),
        const SizedBox(height: 20),
        Text('No staff members yet',
            style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text('Tap "Add" to create your first team member',
            style: TextStyle(
                color: Colors.white.withOpacity(0.2), fontSize: 13)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _openAddModal,
          icon: const Icon(Icons.person_add_outlined, size: 16),
          label: const Text('Add Member'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4f46e5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 12),
          ),
        ),
      ],
    ),
  );

  // ── Error ─────────────────────────────────────────────────────
  Widget _buildError() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.wifi_off_outlined,
            size: 48, color: Colors.white.withOpacity(0.15)),
        const SizedBox(height: 16),
        Text('Failed to load staff',
            style: TextStyle(
                color: Colors.white.withOpacity(0.4), fontSize: 15)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _loadData,
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Retry'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4f46e5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    ),
  );
}
