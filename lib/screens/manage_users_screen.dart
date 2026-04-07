import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/providers/auth_provider.dart';
import 'package:hostel_care/app.dart';
import 'package:hostel_care/widgets/custom_alert.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final List<Map<String, dynamic>> _users = [
    {'id': '1', 'name': 'John Doe', 'email': 'john@example.com', 'role': 'Student', 'status': 'Active'},
    {'id': '2', 'name': 'Jane Smith', 'email': 'jane@example.com', 'role': 'Warden', 'status': 'Active'},
    {'id': '3', 'name': 'Robert Brown', 'email': 'robert@example.com', 'role': 'Admin', 'status': 'Active'},
    {'id': '4', 'name': 'Emily Davis', 'email': 'emily@example.com', 'role': 'Student', 'status': 'Inactive'},
    {'id': '5', 'name': 'Michael Wilson', 'email': 'michael@example.com', 'role': 'Staff', 'status': 'Active'},
  ];

  String _searchQuery = '';

  bool _isCurrentUserAdmin(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final role = auth.user?.role.toLowerCase();
    return role == 'admin';
  }

  void _deleteUser(String id) {
    if (!_isCurrentUserAdmin(context)) {
      _showPermissionDenied();
      return;
    }

    CustomAlert.show(
      context,
      title: 'Delete User?',
      message: 'This action cannot be undone.',
      type: AlertType.warning,
      showCancel: true,
      confirmText: 'Delete',
      onConfirm: () {
        setState(() => _users.removeWhere((u) => u['id'] == id));
        CustomAlert.show(
          context,
          title: 'Deleted',
          message: 'User deleted successfully',
          type: AlertType.success,
        );
      },
    );
  }

  void _editRole(String id, String currentRole) {
    if (!_isCurrentUserAdmin(context)) {
      _showPermissionDenied();
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Role', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Student', 'Warden', 'Admin', 'Staff'].map((role) {
            return Container(
              margin: EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: currentRole == role ? AppColors.accent.withValues(alpha: 0.1) : AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: currentRole == role ? AppColors.accent.withValues(alpha: 0.3) : AppColors.border,
                ),
              ),
              child: ListTile(
                title: Text(role, style: TextStyle(fontWeight: FontWeight.w600)),
                leading: Radio<String>(
                  value: role,
                  groupValue: currentRole,
                  activeColor: AppColors.accent,
                  onChanged: (val) {
                    setState(() {
                      final index = _users.indexWhere((u) => u['id'] == id);
                      if (index != -1) _users[index]['role'] = val;
                    });
                    Navigator.pop(context);
                    CustomAlert.show(
                      context,
                      title: 'Role Changed',
                      message: 'Role changed to $val',
                      type: AlertType.success,
                    );
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showPermissionDenied() {
    CustomAlert.show(
      context,
      title: 'Access Denied',
      message: 'Only Admins can change user roles/delete users.',
      type: AlertType.error,
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.high;
      case 'warden':
        return AppColors.inProgress;
      case 'staff':
        return AppColors.resolved;
      default:
        return AppColors.open;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _isCurrentUserAdmin(context);
    final filteredUsers = _users.where((user) {
      final query = _searchQuery.toLowerCase();
      return user['name'].toLowerCase().contains(query) ||
          user['email'].toLowerCase().contains(query) ||
          user['role'].toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Manage Users'),
        actions: [
          if (!isAdmin)
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.inProgress.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, size: 12, color: AppColors.inProgress),
                    SizedBox(width: 4),
                    Text(
                      'View Only',
                      style: TextStyle(
                        color: AppColors.inProgress,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: const InputDecoration(
                hintText: 'Search users...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                final roleColor = _getRoleColor(user['role']);

                return Container(
                  margin: EdgeInsets.only(bottom: 10),
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            user['name'][0],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user['name'],
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              user['email'],
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: roleColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    user['role'],
                                    style: TextStyle(
                                      color: roleColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (user['status'] == 'Inactive') ...[
                                  SizedBox(width: 6),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.high.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'INACTIVE',
                                      style: TextStyle(
                                        color: AppColors.high,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isAdmin)
                        PopupMenuButton<String>(
                          icon: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.inputFill,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.more_vert_rounded, color: AppColors.textMuted, size: 16),
                          ),
                          onSelected: (value) {
                            if (value == 'role') {
                              _editRole(user['id'], user['role']);
                            } else if (value == 'delete') {
                              _deleteUser(user['id']);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'role', child: Text('Change Role')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete User', style: TextStyle(color: AppColors.high)),
                            ),
                          ],
                        )
                      else
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.inputFill,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.visibility_rounded, color: AppColors.textMuted, size: 16),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
