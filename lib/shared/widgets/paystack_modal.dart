import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/user_provider.dart';
import '../../core/utils/price_format.dart';

/// Simulated Paystack checkout bottom sheet — ports `PaystackModal.vue`.
/// Returns `true` via the sheet's pop value on successful (fake) payment.
class PaystackModal extends StatefulWidget {
  final String bundleName;
  final int price;
  final String? descriptor;
  final String successText;

  const PaystackModal({
    super.key,
    required this.bundleName,
    required this.price,
    this.descriptor,
    required this.successText,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String bundleName,
    required int price,
    String? descriptor,
    required String successText,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaystackModal(
        bundleName: bundleName,
        price: price,
        descriptor: descriptor,
        successText: successText,
      ),
    );
  }

  @override
  State<PaystackModal> createState() => _PaystackModalState();
}

class _PaystackModalState extends State<PaystackModal> {
  static const Color paystackBlue = Color(0xFF00C3F7);
  final _email = TextEditingController();
  final _card = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _processing = false;
  bool _success = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _email.text = context.read<UserProvider>().email;
  }

  @override
  void dispose() {
    _email.dispose();
    _card.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  void _pay() {
    final digits = _card.text.replaceAll(' ', '');
    if (_email.text.isEmpty || !_email.text.contains('@')) {
      setState(() => _error = 'Enter a valid email.');
      return;
    }
    if (digits.length != 16) {
      setState(() => _error = 'Enter a valid 16-digit card number.');
      return;
    }
    if (_expiry.text.length != 5) {
      setState(() => _error = 'Enter expiry as MM/YY.');
      return;
    }
    if (_cvv.text.length != 3) {
      setState(() => _error = 'Enter a 3-digit CVV.');
      return;
    }
    setState(() {
      _error = null;
      _processing = true;
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _processing = false;
          _success = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: _success ? _successView() : _formView(),
        ),
      ),
    );
  }

  Widget _formView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: paystackBlue, borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: const Text('P',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Paystack',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  Text('Secure Payment',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const Spacer(),
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(widget.bundleName,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text(PriceFormat.grouped(widget.price),
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary)),
                if (widget.descriptor != null)
                  Text(widget.descriptor!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                const Text('brgprime.com',
                    style: TextStyle(fontSize: 11, color: AppColors.textLight)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _field('Email', _email, hint: 'you@example.com'),
          const SizedBox(height: 12),
          _field('Card Number', _card,
              hint: '0000 0000 0000 0000',
              keyboard: TextInputType.number,
              formatters: [_CardNumberFormatter()]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _field('Expiry', _expiry,
                    hint: 'MM/YY',
                    keyboard: TextInputType.number,
                    formatters: [_ExpiryFormatter()]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field('CVV', _cvv,
                    hint: '123',
                    keyboard: TextInputType.number,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3)
                    ]),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _processing ? null : _pay,
              style: ElevatedButton.styleFrom(backgroundColor: paystackBlue),
              child: _processing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text('Pay ${PriceFormat.grouped(widget.price)}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _successView() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          const Text('Payment Successful!',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 8),
          Text(widget.successText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c,
      {String? hint,
      TextInputType? keyboard,
      List<TextInputFormatter>? formatters}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          keyboardType: keyboard,
          inputFormatters: formatters,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final trimmed = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buf = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      if (i != 0 && i % 4 == 0) buf.write(' ');
      buf.write(trimmed[i]);
    }
    final text = buf.toString();
    return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    final trimmed = digits.length > 4 ? digits.substring(0, 4) : digits;
    String text = trimmed;
    if (trimmed.length >= 3) {
      text = '${trimmed.substring(0, 2)}/${trimmed.substring(2)}';
    }
    return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length));
  }
}
