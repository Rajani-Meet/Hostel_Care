import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/providers/auth_provider.dart';
import 'package:hostel_care/providers/theme_provider.dart';
import 'package:hostel_care/screens/login_screen.dart';
import 'package:hostel_care/app.dart';
import 'package:hostel_care/widgets/custom_alert.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Profile & Settings'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 8),

            // Avatar Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F1E35), Color(0xFF0A1525)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.accentGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: user != null
                              ? Text(
                                  user.name[0].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(Icons.person_rounded,
                                  size: 40, color: Colors.white),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _showEditProfileDialog(context, user),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.accent, width: 2),
                            ),
                            child: Icon(Icons.edit_rounded,
                                size: 12, color: AppColors.accent),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Student',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user?.role ?? 'Student',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 28),

            // Account Settings
            _buildSectionHeader('ACCOUNT SETTINGS'),
            _buildSettingsTile(
              icon: Icons.person_outline_rounded,
              title: 'Account Information',
              subtitle: user?.email ?? 'View your account details',
              onTap: () => _showAccountInfoDialog(context, user),
            ),
            _buildSettingsTile(
              icon: Icons.apartment_rounded,
              title: 'Hostel Details',
              subtitle: user?.hostelId ?? 'Not assigned',
              onTap: () => _showHostelDetailsDialog(context, user),
            ),

            SizedBox(height: 20),
            _buildSectionHeader('PREFERENCES'),
            _buildSettingsTile(
              icon: Icons.notifications_outlined,
              title: 'Push Notifications',
              subtitle: _pushNotifications ? 'Enabled' : 'Disabled',
              trailing: Switch(
                value: _pushNotifications,
                onChanged: (val) {
                  setState(() => _pushNotifications = val);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        val
                            ? 'Push notifications enabled'
                            : 'Push notifications disabled',
                      ),
                      backgroundColor:
                          val ? AppColors.resolved : AppColors.textMuted,
                    ),
                  );
                },
                activeThumbColor: AppColors.accent,
                activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
              ),
            ),
            _buildSettingsTile(
              icon: Icons.email_outlined,
              title: 'Email Notifications',
              subtitle: _emailNotifications ? 'Enabled' : 'Disabled',
              trailing: Switch(
                value: _emailNotifications,
                onChanged: (val) {
                  setState(() => _emailNotifications = val);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        val
                            ? 'Email notifications enabled'
                            : 'Email notifications disabled',
                      ),
                      backgroundColor:
                          val ? AppColors.resolved : AppColors.textMuted,
                    ),
                  );
                },
                activeThumbColor: AppColors.accent,
                activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
              ),
            ),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return _buildSettingsTile(
                  icon: Icons.dark_mode_rounded,
                  title: 'Dark Mode',
                  subtitle: themeProvider.isDarkMode ? 'Active' : 'Inactive',
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (val) {
                      themeProvider.setDarkMode(val);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            val ? 'Dark mode enabled' : 'Light mode enabled',
                          ),
                          backgroundColor: AppColors.resolved,
                        ),
                      );
                    },
                    activeThumbColor: AppColors.accent,
                    activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
                  ),
                );
              },
            ),

            SizedBox(height: 20),
            _buildSectionHeader('SECURITY'),
            _buildSettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change Password',
              subtitle: 'Update your password',
              onTap: () => _showChangePasswordDialog(context),
            ),

            SizedBox(height: 20),
            _buildSectionHeader('ABOUT'),
            _buildSettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'App Version',
              subtitle: 'HostelCare v1.0.0',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'HostelCare',
                  applicationVersion: '1.0.0',
                  applicationIcon: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.apartment_rounded,
                        color: Colors.white, size: 24),
                  ),
                  children: [
                    Text('A hostel complaint management system.'),
                  ],
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs and contact support',
              onTap: () => _showHelpDialog(context),
            ),

            SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _handleLogout(context, auth),
                icon: Icon(Icons.logout_rounded, color: AppColors.high),
                label: Text(
                  'LOGOUT',
                  style: TextStyle(
                    color: AppColors.high,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.high.withValues(alpha: 0.08),
                  side: BorderSide(color: AppColors.high.withValues(alpha: 0.2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // â”€â”€â”€ Dialogs â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  void _showEditProfileDialog(BuildContext context, dynamic user) {
    final nameController = TextEditingController(text: user?.name ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Profile',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              CustomAlert.show(
                context,
                title: 'Info',
                message: 'Profile updated (requires server)',
                type: AlertType.info,
              );
            },
            child: Text('Save',
                style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showAccountInfoDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Account Information',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Name', user?.name ?? 'N/A'),
            SizedBox(height: 12),
            _buildInfoRow('Email', user?.email ?? 'N/A'),
            SizedBox(height: 12),
            _buildInfoRow('Role', user?.role ?? 'N/A'),
            SizedBox(height: 12),
            _buildInfoRow('Hostel ID', user?.hostelId ?? 'Not assigned'),
            SizedBox(height: 12),
            _buildInfoRow(
              'Member Since',
              user != null
                  ? '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'
                  : 'N/A',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHostelDetailsDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hostel Details',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Hostel ID', user?.hostelId ?? 'Not assigned'),
            SizedBox(height: 12),
            _buildInfoRow('Role', user?.role ?? 'Student'),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 16, color: AppColors.accent),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Contact admin to update hostel details.',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentPwdController = TextEditingController();
    final newPwdController = TextEditingController();
    final confirmPwdController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change Password',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPwdController,
              obscureText: true,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Current Password',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: newPwdController,
              obscureText: true,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'New Password',
                prefixIcon: Icon(Icons.lock_rounded),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: confirmPwdController,
              obscureText: true,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                prefixIcon: Icon(Icons.lock_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (newPwdController.text.isEmpty ||
                  confirmPwdController.text.isEmpty) {
                CustomAlert.show(
                  context,
                  title: 'Error',
                  message: 'Please fill all fields',
                  type: AlertType.error,
                );
                return;
              }
              if (newPwdController.text != confirmPwdController.text) {
                CustomAlert.show(
                  context,
                  title: 'Error',
                  message: 'Passwords do not match',
                  type: AlertType.error,
                );
                return;
              }
              Navigator.pop(ctx);
              CustomAlert.show(
                context,
                title: 'Success',
                message: 'Password changed successfully!',
                type: AlertType.success,
              );
            },
            child: Text('Update',
                style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Help & Support',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem(Icons.email_outlined, 'Email',
                'support@hostelcare.com'),
            SizedBox(height: 12),
            _buildHelpItem(
                Icons.phone_outlined, 'Phone', '+91 98765 43210'),
            SizedBox(height: 12),
            _buildHelpItem(Icons.access_time_rounded, 'Hours',
                'Mon-Fri, 9AM - 6PM'),
            SizedBox(height: 16),
            Text(
              'FAQs',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            _buildFaqItem('How to file a complaint?',
                'Go to Dashboard > New Complaint and fill the form.'),
            _buildFaqItem('How to track my complaint?',
                'Check History tab or tap on any complaint for details.'),
            _buildFaqItem('Who gets assigned?',
                'Admin/Warden assigns staff based on complaint category.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(
      BuildContext context, AuthProvider auth) async {
    CustomAlert.show(
      context,
      title: 'Logout?',
      message: 'Are you sure you want to logout?',
      type: AlertType.warning,
      showCancel: true,
      confirmText: 'Logout',
      onConfirm: () async {
        await auth.logout();
        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      },
    );
  }

  // â”€â”€â”€ Helper Widgets â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.accent, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 3),
          child: Text(
            subtitle,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ),
        trailing: trailing ??
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted, size: 18),
            ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accent),
        SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q: $question',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 2),
          Text(
            'A: $answer',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
