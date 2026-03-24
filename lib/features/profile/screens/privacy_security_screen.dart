import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'privacy/change_password_screen.dart';
import 'privacy/two_factor_auth_screen.dart';
import 'privacy/profile_privacy_screen.dart';
import 'privacy/data_management_screen.dart';
import 'privacy/delete_account_screen.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _biometricEnabled = true;
  bool _locationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Privacy & Security',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: AppColors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Security',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
                child: Column(
                  children: [
                    _buildTile(context, Icons.lock_outline, 'Change Password', 'Update your account password regularly'),
                    _buildDivider(),
                    _buildTile(context, Icons.fingerprint, 'Biometric Lock', 'Use fingerprint or face recognition', 
                      trailing: Switch(
                        value: _biometricEnabled, 
                        activeThumbColor: AppColors.primary, 
                        onChanged: (v) => setState(() => _biometricEnabled = v),
                      )),
                    _buildDivider(),
                    _buildTile(context, Icons.security_outlined, 'Two-Factor Authentication', 'Add an extra layer of security'),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
              child: Text(
                'Privacy',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
                child: Column(
                  children: [
                    _buildTile(context, Icons.visibility_outlined, 'Profile Privacy', 'Manage who can see your activity'),
                    _buildDivider(),
                    _buildTile(context, Icons.location_on_outlined, 'Location Services', 'Manage search results near you',
                      trailing: Switch(
                        value: _locationEnabled, 
                        activeThumbColor: AppColors.primary, 
                        onChanged: (v) => setState(() => _locationEnabled = v),
                      )),
                    _buildDivider(),
                    _buildTile(context, Icons.history, 'Search History', 'Clear or manage your recent searches'),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
              child: Text(
                'Data & Support',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
                child: Column(
                  children: [
                    _buildTile(context, Icons.download_outlined, 'Download Your Data', 'Get a copy of your account information'),
                    _buildDivider(),
                    _buildTile(context, Icons.delete_outline, 'Delete Account', 'Permanently remove your account and data', color: AppColors.error),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildDivider() => const Divider(height: 1, indent: 64, color: AppColors.border);

  Widget _buildTile(BuildContext context, IconData icon, String title, String subtitle, {Widget? trailing, Color? color}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color ?? AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
      onTap: () {
        if (trailing != null) return; // Switches handle their own taps
        
        if (title == 'Change Password') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
        } else if (title == 'Two-Factor Authentication') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const TwoFactorAuthScreen()));
        } else if (title == 'Profile Privacy') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePrivacyScreen()));
        } else if (title == 'Download Your Data') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const DataManagementScreen()));
        } else if (title == 'Delete Account') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const DeleteAccountScreen()));
        } else if (title == 'Search History') {
          _showClearHistoryDialog();
        }
      },
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Search History?'),
        content: const Text('This will remove all your recent searches across all devices.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context), 
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear History'),
          ),
        ],
      ),
    );
  }
}
