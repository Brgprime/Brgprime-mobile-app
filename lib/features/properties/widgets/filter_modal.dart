import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/property_provider.dart';

/// Bottom-sheet filter — ports `FilterModal.vue`.
class FilterModal extends StatefulWidget {
  final FilterOptions initial;
  final ValueChanged<FilterOptions> onApply;
  final VoidCallback onReset;

  const FilterModal({
    super.key,
    required this.initial,
    required this.onApply,
    required this.onReset,
  });

  static Future<void> show(
    BuildContext context, {
    required FilterOptions initial,
    required ValueChanged<FilterOptions> onApply,
    required VoidCallback onReset,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          FilterModal(initial: initial, onApply: onApply, onReset: onReset),
    );
  }

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late FilterOptions _f;
  late TextEditingController _min;
  late TextEditingController _max;

  static const _types = [
    'All', 'Apartment', 'House', 'Duplex', 'Studio',
    'Bungalow', 'Terrace', 'Penthouse', 'Commercial', 'Land'
  ];
  static const _beds = ['Any', '1+', '2+', '3+', '4+', '5+'];
  static const _baths = ['Any', '1+', '2+', '3+', '4+'];

  final _fmt = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _f = widget.initial.copy();
    _min = TextEditingController(text: _fmt.format(_f.minPrice));
    _max = TextEditingController(text: _fmt.format(_f.maxPrice));
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scroll) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Filter Properties',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary)),
                      Text('Narrow down your results',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  _label('Price Range'),
                  Row(
                    children: [
                      Expanded(child: _priceField('Min (₦)', _min, (v) => _f.minPrice = v)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('—'),
                      ),
                      Expanded(child: _priceField('Max (₦)', _max, (v) => _f.maxPrice = v)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _label('Property Type'),
                  _chips(_types, _f.propertyType,
                      (v) => setState(() => _f.propertyType = v)),
                  const SizedBox(height: 20),
                  _label('Bedrooms'),
                  _chips(_beds, _f.bedrooms,
                      (v) => setState(() => _f.bedrooms = v)),
                  const SizedBox(height: 20),
                  _label('Bathrooms'),
                  _chips(_baths, _f.bathrooms,
                      (v) => setState(() => _f.bathrooms = v)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Verified Listings Only',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.secondary)),
                            Text('Show agent-verified properties',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        const Spacer(),
                        Switch(
                          value: _f.verifiedOnly,
                          onChanged: (v) => setState(() => _f.verifiedOnly = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onReset();
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                            minimumSize: const Size(0, 50),
                            side: const BorderSide(color: AppColors.border)),
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onApply(_f);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 50)),
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary)),
      );

  Widget _priceField(String label, TextEditingController c, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(prefixText: '₦ '),
          onChanged: (v) {
            final digits = v.replaceAll(',', '');
            final n = double.tryParse(digits) ?? 0;
            onChanged(n);
            final formatted = digits.isEmpty ? '' : _fmt.format(n);
            c.value = TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length));
          },
        ),
      ],
    );
  }

  Widget _chips(List<String> options, String selected, ValueChanged<String> onTap) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final active = o == selected;
        return GestureDetector(
          onTap: () => onTap(o),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: active ? AppColors.primary : AppColors.border),
            ),
            child: Text(o,
                style: TextStyle(
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13)),
          ),
        );
      }).toList(),
    );
  }
}
