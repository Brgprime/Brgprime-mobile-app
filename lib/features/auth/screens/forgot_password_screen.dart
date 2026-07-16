import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

enum _Step { request, reset, done }

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  _Step _step = _Step.request;
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/auth/forgot-password'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': _email.text.trim()}),
          )
          .timeout(AppConstants.apiTimeout);
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode >= 400) {
        throw Exception(json['error']?['message'] ?? 'Could not send code.');
      }
      // Dev convenience: prefill the code if the backend returned it (no email provider).
      final devOtp = json['data']?['devOtp'];
      if (devOtp is String) _code.text = devOtp;
      if (mounted) setState(() => _step = _Step.reset);
    } catch (e) {
      if (mounted) setState(() => _error = _clean(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_newPassword.text.length < AppConstants.minPasswordLength) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (_newPassword.text != _confirmPassword.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/auth/reset-password'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': _email.text.trim(),
              'code': _code.text.trim(),
              'newPassword': _newPassword.text,
            }),
          )
          .timeout(AppConstants.apiTimeout);
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode >= 400) {
        throw Exception(json['error']?['message'] ?? 'Could not reset password.');
      }
      if (mounted) setState(() => _step = _Step.done);
    } catch (e) {
      if (mounted) setState(() => _error = _clean(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 24,
                      offset: Offset(0, 4)),
                ],
              ),
              child: switch (_step) {
                _Step.request => _requestView(),
                _Step.reset => _resetView(),
                _Step.done => _doneView(),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBadge(IconData icon, Color color) => Center(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18)),
          child: Icon(icon, color: color, size: 30),
        ),
      );

  Widget _errorText() => _error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!,
              style: const TextStyle(color: AppColors.error, fontSize: 13)),
        );

  Widget _requestView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _iconBadge(Icons.vpn_key_outlined, AppColors.primary),
        const SizedBox(height: 18),
        const Center(
          child: Text('Reset password',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text("Enter your email and we'll send a 6-digit code",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 24),
        const Text('Email Address',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.mail_outline)),
        ),
        _errorText(),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : _requestCode,
            child: _loading ? _spinner() : const Text('Send Code'),
          ),
        ),
        const SizedBox(height: 16),
        _signInLink(),
      ],
    );
  }

  Widget _resetView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _iconBadge(Icons.lock_reset_outlined, AppColors.primary),
        const SizedBox(height: 18),
        const Center(
          child: Text('Enter code',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text('We sent a code to ${_email.text}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 24),
        const Text('6-Digit Code',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _code,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 8),
          decoration: const InputDecoration(hintText: '000000', counterText: ''),
        ),
        const SizedBox(height: 12),
        const Text('New Password',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _newPassword,
          obscureText: _obscure,
          decoration: InputDecoration(
            hintText: 'At least 8 characters',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Confirm Password',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _confirmPassword,
          obscureText: _obscure,
          decoration: const InputDecoration(
              hintText: 'Re-enter password',
              prefixIcon: Icon(Icons.lock_outline)),
        ),
        _errorText(),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : _resetPassword,
            child: _loading ? _spinner() : const Text('Reset Password'),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: _loading ? null : _requestCode,
            child: const Text("Didn't get it? Resend code"),
          ),
        ),
      ],
    );
  }

  Widget _doneView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _iconBadge(Icons.check_circle_outline, AppColors.success),
        const SizedBox(height: 18),
        const Center(
          child: Text('Password reset!',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text('You can now sign in with your new password.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text('Back to Sign In'),
          ),
        ),
      ],
    );
  }

  Widget _spinner() => const SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white));

  Widget _signInLink() => Center(
        child: GestureDetector(
          onTap: () => context.go('/login'),
          child: RichText(
            text: const TextSpan(
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              children: [
                TextSpan(text: 'Remembered it? '),
                TextSpan(
                    text: 'Sign In',
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}
