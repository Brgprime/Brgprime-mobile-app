import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscureCurrent = true;
  bool _profileVisibility = true;
  bool _emailNotif = true;
  bool _smsNotif = false;
  bool _twoFactor = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _updatePassword() {
    if (_new.text.length < 8) {
      _toast('Password must be at least 8 characters.');
      return;
    }
    if (_new.text != _confirm.text) {
      _toast('Passwords do not match.');
      return;
    }
    _toast('Password updated successfully!');
    _current.clear();
    _new.clear();
    _confirm.clear();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Change Password',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary)),
              const SizedBox(height: 16),
              _pwField('Current Password', _current,
                  obscure: _obscureCurrent,
                  toggle: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent)),
              _pwField('New Password', _new, hint: 'Min 8 characters'),
              _pwField('Confirm New Password', _confirm,
                  hint: 'Repeat new password'),
              const SizedBox(height: 4),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: _updatePassword,
                    child: const Text('Update Password')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PRIVACY SETTINGS',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              _toggle('Profile Visibility', 'Allow others to find your profile',
                  _profileVisibility, (v) => setState(() => _profileVisibility = v)),
              _toggle('Email Notifications', 'Receive email alerts for inquiries',
                  _emailNotif, (v) => setState(() => _emailNotif = v)),
              _toggle('SMS Notifications', 'Receive SMS for important updates',
                  _smsNotif, (v) => setState(() => _smsNotif = v)),
              _toggle('Two-Factor Authentication',
                  'Add extra security to your account', _twoFactor,
                  (v) => setState(() => _twoFactor = v)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Danger Zone',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.error)),
              const SizedBox(height: 8),
              const Text(
                  'Permanently delete your account and all associated data. This action cannot be undone.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error)),
                  child: const Text('Delete Account'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        child: child,
      );

  Widget _pwField(String label, TextEditingController c,
      {String? hint, bool obscure = true, VoidCallback? toggle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.secondary)),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            obscureText: obscure,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: toggle != null
                  ? IconButton(
                      icon: Icon(obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: toggle)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
