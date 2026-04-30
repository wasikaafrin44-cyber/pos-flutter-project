import 'package:flutter/material.dart';
import '../models/role_model.dart';
import '../services/role_service.dart';
import '../widgets/app_drawer.dart';

class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  final RoleService _roleService = RoleService();

  List<RoleModel> _roles = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  // ── Data ──────────────────────────────────────────────────────
  Future<void> _loadRoles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final roles = await _roleService.getRoles();
      setState(() {
        _roles = roles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteRole(int id) async {
    final confirm = await _showConfirmDialog();
    if (!confirm) return;
    try {
      await _roleService.deleteRole(id);
      _showSnackBar('Role deleted successfully', isError: false);
      _loadRoles();
    } catch (e) {
      _showSnackBar('Failed to delete role', isError: true);
    }
  }

  // ── Modal ─────────────────────────────────────────────────────
  void _openAddModal() {
    _showRoleModal(null);
  }

  void _openEditModal(RoleModel role) {
    _showRoleModal(role);
  }

  void _showRoleModal(RoleModel? role) {
    final isEditing = role != null;
    final nameController = TextEditingController(text: role?.name ?? '');
    final descController = TextEditingController(text: role?.description ?? '');
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1e293b),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: Colors.white.withOpacity(0.08))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4f46e5).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isEditing
                              ? Icons.edit_outlined
                              : Icons.shield_outlined,
                          color: const Color(0xFF818cf8),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isEditing ? 'Edit Role' : 'Add New Role',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(Icons.close,
                            color: Colors.white.withOpacity(0.4), size: 20),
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
                        _buildLabel('ROLE NAME'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: nameController,
                          hint: 'e.g. ADMIN, CASHIER',
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Role name is required' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('DESCRIPTION'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: descController,
                          hint: 'Describe the role...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),

                        // Save button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => isSaving = true);
                              try {
                                final newRole = RoleModel(
                                  id: role?.id ?? 0,
                                  name: nameController.text.trim(),
                                  description: descController.text.trim(),
                                  permissions: role?.permissions ?? [],
                                );
                                if (isEditing) {
                                  await _roleService.updateRole(newRole);
                                  _showSnackBar('Role updated successfully',
                                      isError: false);
                                } else {
                                  await _roleService.addRole(newRole);
                                  _showSnackBar('Role added successfully',
                                      isError: false);
                                }
                                if (mounted) Navigator.of(ctx).pop();
                                _loadRoles();
                              } catch (e) {
                                _showSnackBar('Operation failed', isError: true);
                                setModalState(() => isSaving = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4f46e5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: isSaving
                                ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                                : Text(
                              isEditing ? 'Update Role' : 'Save Role',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Cancel button
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white54,
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _buildLabel(String text) => Text(
    text,
    style: TextStyle(
      color: Colors.white.withOpacity(0.4),
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
          filled: true,
          fillColor: const Color(0xFF0f172a),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF4f46e5)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );

  Future<bool> _showConfirmDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Role',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete this role?',
          style: TextStyle(color: Colors.white.withOpacity(0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF4f46e5),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.all(12),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      drawer: const AppDrawer(
        userRole: 'ADMIN',
        userEmail: 'admin@pos.com',
        currentRoute: '/roles',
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
            Text('Employee Roles',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text('Manage access levels and permissions',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _openAddModal,
              icon: const Icon(Icons.shield_outlined, size: 16),
              label: const Text('Add Role',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4f46e5),
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          : _roles.isEmpty
          ? _buildEmpty()
          : _buildRolesList(),
    );
  }

  Widget _buildRolesList() {
    return RefreshIndicator(
      onRefresh: _loadRoles,
      color: const Color(0xFF4f46e5),
      backgroundColor: const Color(0xFF1e293b),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1e293b),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(
                    width: 40,
                    child: Text('ID',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1))),
                const Expanded(
                  flex: 2,
                  child: Text('ROLE NAME',
                      style: TextStyle(
                          color: Color(0xFF4f46e5),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1)),
                ),
                const Expanded(
                  flex: 3,
                  child: Text('DESCRIPTION',
                      style: TextStyle(
                          color: Color(0xFF4f46e5),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1)),
                ),
                SizedBox(
                    width: 70,
                    child: Text('ACTIONS',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1))),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Role rows
          ..._roles.map((role) => _buildRoleCard(role)),
        ],
      ),
    );
  }

  Widget _buildRoleCard(RoleModel role) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // ID
          SizedBox(
            width: 40,
            child: Text(
              '#${role.id}',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),

          // Role Name
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF4f46e5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                role.name,
                style: const TextStyle(
                    color: Color(0xFF818cf8),
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Description
          Expanded(
            flex: 3,
            child: Text(
              role.description.isNotEmpty ? role.description : '—',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Actions
          SizedBox(
            width: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildIconBtn(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF818cf8),
                  onTap: () => _openEditModal(role),
                ),
                const SizedBox(width: 4),
                _buildIconBtn(
                  icon: Icons.delete_outline,
                  color: Colors.redAccent,
                  onTap: () => _deleteRole(role.id),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
      );

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.shield_outlined,
            size: 64, color: Colors.white.withOpacity(0.1)),
        const SizedBox(height: 16),
        Text('No roles created yet',
            style: TextStyle(
                color: Colors.white.withOpacity(0.3), fontSize: 16)),
        const SizedBox(height: 8),
        Text('Tap "Add Role" to create your first role',
            style: TextStyle(
                color: Colors.white.withOpacity(0.2), fontSize: 13)),
      ],
    ),
  );

  Widget _buildError() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.wifi_off_outlined,
            size: 48, color: Colors.white.withOpacity(0.2)),
        const SizedBox(height: 12),
        Text('Failed to load roles',
            style: TextStyle(
                color: Colors.white.withOpacity(0.4), fontSize: 15)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _loadRoles,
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
