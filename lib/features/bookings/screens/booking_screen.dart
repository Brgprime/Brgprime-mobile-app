import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/services/api_client.dart';
import '../../../core/utils/price_format.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  DateTime? _date;
  String? _time;
  int _state = 0; // 0=form, 1=submitting, 2=done

  static const _slots = [
    '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM',
    '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM'
  ];

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.isEmpty || _phone.text.isEmpty || _date == null || _time == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields.')));
      return;
    }
    final id = GoRouterState.of(context).uri.queryParameters['id'];
    setState(() => _state = 1);
    try {
      await ApiClient.instance.post('/viewings', body: {
        'propertyId': id,
        'fullName': _name.text,
        'phone': _phone.text.startsWith('0') ? _phone.text : '0${_phone.text}',
        'email': _email.text,
        'date': DateFormat('yyyy-MM-dd').format(_date!),
        'time': _time,
        'message': _message.text,
      });
      if (!mounted) return;
      setState(() => _state = 2);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Viewing confirmed for ${DateFormat('MMM d, yyyy').format(_date!)} at $_time!')));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _state = 0);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = GoRouterState.of(context).uri.queryParameters['id'];
    final p = id != null ? context.read<PropertyProvider>().getById(id) : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (p != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: p.coverImage.startsWith('assets/')
                        ? Image.asset(p.coverImage, fit: BoxFit.cover)
                        : Container(color: AppColors.borderLight),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondary)),
                      Text(p.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(PriceFormat.withSuffix(p.price, p.listingType),
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (_state == 2)
          _successCard()
        else
          _formCard(),
      ],
    );
  }

  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Schedule a Viewing',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 16),
          _label('Full Name', required: true),
          TextField(controller: _name),
          const SizedBox(height: 14),
          _label('Phone', required: true),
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
                    controller: _phone, keyboardType: TextInputType.phone),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _label('Email'),
          TextField(
              controller: _email, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _label('Preferred Date', required: true),
          GestureDetector(
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Text(
                      _date == null
                          ? 'Select a date'
                          : DateFormat('MMM d, yyyy').format(_date!),
                      style: TextStyle(
                          color: _date == null
                              ? AppColors.textLight
                              : AppColors.secondary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _label('Preferred Time', required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map((s) {
              final active = _time == s;
              return GestureDetector(
                onTap: () => setState(() => _time = s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: active ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(s,
                      style: TextStyle(
                          color: active ? Colors.white : AppColors.textSecondary,
                          fontSize: 13)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _label('Message'),
          TextField(controller: _message, maxLines: 3),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _state == 1 ? null : _submit,
              child: _state == 1
                  ? const Text('Booking…')
                  : const Text('Confirm Booking'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _successCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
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
          const Text('Viewing Booked!',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 8),
          Text(
            'Your viewing is scheduled for ${DateFormat('MMM d, yyyy').format(_date!)} at $_time.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => context.go('/properties'),
              child: const Text('Browse More Properties'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(TextSpan(
          text: text,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.secondary),
          children: required
              ? const [TextSpan(text: ' *', style: TextStyle(color: AppColors.error))]
              : null,
        )),
      );
}
