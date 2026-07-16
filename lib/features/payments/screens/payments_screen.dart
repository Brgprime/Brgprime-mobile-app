import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_client.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final _api = ApiClient.instance;
  final _money = NumberFormat.decimalPattern('en_NG');

  List<Map<String, dynamic>> _rows = [];
  Map<String, dynamic> _summary = {
    'received': 0,
    'pending': 0,
    'overdue': 0,
    'thisMonth': 0,
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _api.get('/payments');
      setState(() {
        _rows = (res.data as List).cast<Map<String, dynamic>>();
        _summary = res.meta?['summary'] as Map<String, dynamic>? ?? _summary;
        _loading = false;
      });
    } on ApiException {
      setState(() => _loading = false);
    }
  }

  String _fmtMoney(num n) {
    if (n >= 1e9) return '₦${(n / 1e9).toStringAsFixed(1)}B';
    if (n >= 1e6) return '₦${(n / 1e6).toStringAsFixed(1)}M';
    if (n >= 1e3) return '₦${(n / 1e3).toStringAsFixed(0)}k';
    return '₦${_money.format(n)}';
  }

  Color _statusColor(String s) => switch (s) {
        'Paid' => AppColors.success,
        'Pending' => AppColors.warning,
        'Overdue' => AppColors.error,
        _ => AppColors.primary,
      };

  Future<void> _recordDialog() async {
    final name = TextEditingController();
    final property = TextEditingController();
    final amount = TextEditingController();
    String status = 'Paid';
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Payment'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Tenant Name')),
              TextField(controller: property, decoration: const InputDecoration(labelText: 'Property')),
              TextField(
                  controller: amount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₦)')),
              const SizedBox(height: 8),
              StatefulBuilder(
                builder: (ctx, setLocal) => DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const ['Paid', 'Pending', 'Overdue', 'Partial']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setLocal(() => status = v ?? 'Paid'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await _api.post('/payments', body: {
                  'tenantName': name.text,
                  'property': property.text,
                  'amount': int.tryParse(amount.text.replaceAll(RegExp(r'\D'), '')) ?? 0,
                  'status': status,
                });
                if (ctx.mounted) Navigator.pop(ctx);
                await _load();
              } on ApiException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.message)));
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _recordDialog,
        icon: const Icon(Icons.add),
        label: const Text('Record'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _summaryCard('Total Received', _summary['received'], AppColors.success),
                    _summaryCard('Pending', _summary['pending'], AppColors.warning),
                    _summaryCard('Overdue', _summary['overdue'], AppColors.error),
                    _summaryCard('This Month', _summary['thisMonth'], AppColors.primary),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Payment History',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.secondary)),
                const SizedBox(height: 12),
                if (_rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text('No payments yet.', style: TextStyle(color: AppColors.textSecondary))),
                  )
                else
                  ..._rows.map(_paymentRow),
              ],
            ),
    );
  }

  Widget _summaryCard(String label, dynamic value, Color color) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_fmtMoney((value as num?) ?? 0),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      );

  Widget _paymentRow(Map<String, dynamic> p) {
    final status = p['status'] as String;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _statusColor(status).withValues(alpha: 0.12),
            child: Icon(Icons.receipt_long, color: _statusColor(status), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['tenantName'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.secondary)),
                Text(p['property'] ?? '',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₦${_money.format((p['amount'] as num?) ?? 0)}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.secondary)),
              Text(status, style: TextStyle(fontSize: 12, color: _statusColor(status), fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
