import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pinput/pinput.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/services/api_client.dart';
import '../../../shared/widgets/brand_logo.dart';
import '../widgets/social_login_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 1; // 1=details, 2=otp, 3=success
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _otp = TextEditingController();
  bool _obscure = true;
  bool _agree = false;
  bool _loading = false;
  bool _verifying = false;
  String? _error;
  String? _otpError;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _phone, _password, _confirm, _otp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submitDetails() async {
    if (_password.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (!_agree) {
      setState(() => _error = 'Please accept the Terms & Privacy Policy.');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final data = await context.read<UserProvider>().register(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            email: _email.text.trim(),
            phone: '0${_phone.text.trim()}',
            password: _password.text,
          );
      // Dev convenience: prefill the code when no email provider is configured.
      if (data['devOtp'] is String) _otp.text = data['devOtp'] as String;
      setState(() {
        _otpError = null;
        _step = 2;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _otpError = null;
    });
    try {
      await context.read<UserProvider>().verifyOtp(
            email: _email.text.trim(),
            code: _otp.text.trim(),
          );
      setState(() => _step = 3);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) context.go('/dashboard');
    } on ApiException catch (e) {
      setState(() {
        _otpError = e.message;
        _otp.clear();
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _otpError = null;
      _otp.clear();
    });
    try {
      final data = await context.read<UserProvider>().resendOtp(_email.text.trim());
      if (data['devOtp'] is String) _otp.text = data['devOtp'] as String;
    } on ApiException catch (e) {
      setState(() => _otpError = e.message);
    }
  }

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
              child: _step == 1
                  ? _detailsStep()
                  : _step == 2
                      ? _otpStep()
                      : _successStep(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(String title, String stepText, double progress) {
    return Column(
      children: [
        const Center(child: BrandLogo(size: 64)),
        const SizedBox(height: 18),
        Center(
          child: Text(title,
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(stepText,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: AppColors.borderLight,
          ),
        ),
      ],
    );
  }

  Widget _detailsStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header('Create account', 'Step 1 of 2', 0.5),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _labeledField('First Name', _first, hint: 'Tunde')),
            const SizedBox(width: 12),
            Expanded(child: _labeledField('Last Name', _last, hint: 'Adeyemi')),
          ],
        ),
        const SizedBox(height: 14),
        _labeledField('Email', _email,
            hint: 'you@example.com', icon: Icons.mail_outline),
        const SizedBox(height: 14),
        const Text('Phone Number',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text('+234',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: '8012345678'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _labeledField('Password', _password,
            hint: 'Min 8 characters',
            icon: Icons.lock_outline,
            obscure: _obscure,
            suffix: IconButton(
              icon: Icon(_obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            )),
        const SizedBox(height: 14),
        _labeledField('Confirm Password', _confirm,
            hint: 'Repeat password', icon: Icons.lock_outline, obscure: true),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
                value: _agree,
                onChanged: (v) => setState(() => _agree = v ?? false)),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                    children: [
                      TextSpan(text: 'I agree to the '),
                      TextSpan(
                          text: 'Terms & Conditions',
                          style: TextStyle(color: AppColors.primary)),
                      TextSpan(text: ' and '),
                      TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(_error!,
              style: const TextStyle(color: AppColors.error, fontSize: 12)),
        ],
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: ElevatedButton(
              onPressed: _loading ? null : _submitDetails,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Create Account')),
        ),
        const SizedBox(height: 18),
        Row(
          children: const [
            Expanded(child: Divider(color: AppColors.border)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('or sign up with',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ),
            Expanded(child: Divider(color: AppColors.border)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: SocialLoginButton(
                    label: 'Google',
                    onPressed: () => setState(() => _step = 2),
                    icon: FontAwesomeIcons.google,
                    iconColor: const Color(0xFFEA4335))),
            const SizedBox(width: 12),
            Expanded(
                child: SocialLoginButton(
                    label: 'Facebook',
                    onPressed: () => setState(() => _step = 2),
                    icon: FontAwesomeIcons.facebookF,
                    iconColor: const Color(0xFF1877F2))),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: GestureDetector(
            onTap: () => context.go('/login'),
            child: const Text.rich(
              TextSpan(
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                children: [
                  TextSpan(text: 'Already have an account? '),
                  TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _otpStep() {
    final defaultPin = PinTheme(
      width: 52,
      height: 56,
      textStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header('Verify email', 'Step 2 of 2', 1.0),
        const SizedBox(height: 22),
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.verified_user_outlined,
                color: AppColors.primary, size: 28),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: AppColors.textSecondary),
              children: [
                const TextSpan(text: 'Enter the 6-digit code sent to\n'),
                TextSpan(
                    text: _email.text.isEmpty ? 'your email' : _email.text,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary)),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Pinput(
            length: 6,
            controller: _otp,
            defaultPinTheme: defaultPin,
            focusedPinTheme: defaultPin.copyWith(
              decoration: defaultPin.decoration!.copyWith(
                border: Border.all(color: AppColors.primary, width: 2),
              ),
            ),
            onCompleted: (_) => _verify(),
          ),
        ),
        if (_otpError != null) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(_otpError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12)),
          ),
        ],
        const SizedBox(height: 16),
        Center(
          child: GestureDetector(
            onTap: _resend,
            child: const Text.rich(
              TextSpan(
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                children: [
                  TextSpan(text: "Didn't get it? "),
                  TextSpan(
                      text: 'Resend code',
                      style: TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton(
              onPressed: _verifying ? null : _verify,
              child: _verifying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Verify & Continue')),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('← Go back',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
        ),
      ],
    );
  }

  Widget _successStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(size: 64),
        const SizedBox(height: 18),
        const Text("You're all set!",
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        const Text('Welcome to BRG Prime',
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 28),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              shape: BoxShape.circle),
          child: const Icon(Icons.check_circle,
              color: AppColors.success, size: 44),
        ),
        const SizedBox(height: 16),
        const Text('Account created!',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        Text(
            'Welcome to BRG Prime, ${_first.text.isEmpty ? 'there' : _first.text}!',
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        const Text('Redirecting to dashboard...',
            style: TextStyle(fontSize: 12, color: AppColors.textLight)),
        const SizedBox(height: 20),
        const SizedBox(
          width: 160,
          child: LinearProgressIndicator(
            minHeight: 4,
            backgroundColor: AppColors.borderLight,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _labeledField(String label, TextEditingController c,
      {String? hint, IconData? icon, bool obscure = false, Widget? suffix}) {
    return Column(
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
            prefixIcon: icon != null ? Icon(icon) : null,
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}
