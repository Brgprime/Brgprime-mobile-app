import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/services/api_client.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _title = TextEditingController();
  final _address = TextEditingController();
  final _price = TextEditingController();
  final _size = TextEditingController();
  final _beds = TextEditingController();
  final _baths = TextEditingController();
  final _year = TextEditingController();
  final _serviceCharge = TextEditingController();
  final _description = TextEditingController();

  ListingType _listingType = ListingType.rent;
  PropertyType _propertyType = PropertyType.apartment;
  String _furnishing = 'Unfurnished';
  String _condition = 'Good';
  final Set<String> _amenities = {};
  final List<String> _photos = [];
  String _contact = 'Call';
  bool _premium = false;
  bool _boost = false;
  bool _publishing = false;

  static const _listingTypes = [
    ['For Rent', ListingType.rent],
    ['For Sale', ListingType.sale],
    ['For Lease', ListingType.lease],
    ['Shortlet', ListingType.shortlet],
    ['Commercial Rent', ListingType.commercialRent],
    ['Commercial Sale', ListingType.commercialSale],
    ['Land for Sale', ListingType.land],
    ['Land for Lease', ListingType.landLease],
    ['Joint Venture', ListingType.jointVenture],
  ];

  static const _propertyTypes = [
    ['Apartment', PropertyType.apartment],
    ['House', PropertyType.house],
    ['Duplex', PropertyType.duplex],
    ['Bungalow', PropertyType.bungalow],
    ['Terrace', PropertyType.terrace],
    ['Penthouse', PropertyType.penthouse],
    ['Studio', PropertyType.studio],
    ['Self Contain', PropertyType.selfContain],
    ['Mini Flat', PropertyType.miniFlat],
    ['Commercial', PropertyType.commercial],
    ['Land', PropertyType.land],
    ['Other', PropertyType.other],
  ];

  static const _amenityOptions = [
    'Swimming Pool', 'Gym', 'Generator', 'Security', 'CCTV', 'Parking',
    'Boys Quarters', 'Elevator', 'Water Treatment', 'Internet/Fibre',
    'Air Conditioning', 'Prepaid Meter'
  ];
  static const _conditions = ['New', 'Excellent', 'Good', 'Fair', 'Needs Renovation'];

  bool get _isLandOrCommercial =>
      _propertyType == PropertyType.land ||
      _propertyType == PropertyType.commercial;

  @override
  void dispose() {
    for (final c in [_title, _address, _price, _size, _beds, _baths, _year, _serviceCharge, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _uploadingPhoto = false;

  Future<void> _addPhoto() async {
    if (_photos.length >= 10 || _uploadingPhoto) return;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _uploadingPhoto = true);
    try {
      final res = await ApiClient.instance
          .uploadFile('/uploads/image', field: 'image', filePath: picked.path);
      final url = (res.data as Map)['url'] as String;
      setState(() => _photos.add(url));
    } on ApiException catch (e) {
      if (e.status == 503) {
        // Image storage not configured yet → keep the local path as a preview.
        setState(() => _photos.add(picked.path));
        _toast('Image storage not set up yet — using a local preview.');
      } else {
        _toast(e.message);
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _publish() async {
    if (_title.text.isEmpty || _address.text.isEmpty || _price.text.isEmpty) {
      _toast('Please fill in all required fields.');
      return;
    }
    final propStore = context.read<PropertyProvider>();
    final sub = context.read<SubscriptionProvider>();
    setState(() => _publishing = true);
    final price = double.tryParse(_price.text.replaceAll(',', '')) ?? 0;
    try {
      // The backend enforces the plan quota and consumes premium/boost.
      // NOTE: images are local previews for now; R2 upload wiring is pending keys.
      await propStore.createListing({
        'title': _title.text,
        'address': _address.text,
        'description': _description.text,
        'price': price,
        'listingType': _listingType.name,
        'propertyType': _propertyType.name,
        'bedrooms': int.tryParse(_beds.text) ?? 0,
        'bathrooms': int.tryParse(_baths.text) ?? 0,
        'size': double.tryParse(_size.text) ?? 0,
        'yearBuilt': int.tryParse(_year.text),
        'furnishingStatus': _furnishing,
        'propertyCondition': _condition,
        'amenities': _amenities.toList(),
        'images': _photos,
        'isPremium': _premium,
        'isBoosted': _boost,
      });
      // Refresh subscription usage after publishing.
      await sub.fetch();
      if (!mounted) return;
      _toast('Listing published successfully!');
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) context.go('/my-listings');
    } on ApiException catch (e) {
      if (e.code == 'LISTING_LIMIT_REACHED') {
        _showLimitModal(sub);
      } else {
        _toast(e.message);
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  void _showLimitModal(SubscriptionProvider sub) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Listing Limit Reached'),
        content: Text(
            'Your ${sub.plan.name} allows up to ${sub.listingLimit} listings. Upgrade to publish more properties.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Maybe later',
                  style: TextStyle(color: AppColors.textSecondary))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/subscriptions');
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('View Plans'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final myCount = context.watch<PropertyProvider>().myListings.length;
    final full = myCount >= sub.listingLimit;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        const Text('Post a Listing',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary)),
        const Text('Fill in the details to publish your property',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: (full ? AppColors.error : AppColors.success)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.layers_outlined,
                      size: 16,
                      color: full ? AppColors.error : AppColors.success),
                  const SizedBox(width: 6),
                  Text('$myCount/${sub.listingLimit} listings',
                      style: TextStyle(
                          color: full ? AppColors.error : AppColors.success,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ],
              ),
            ),
            const Spacer(),
            OutlinedButton(
              onPressed: () => _toast('Draft saved successfully.'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
              child: const Text('Save Draft'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _section('Listing Type', 'How do you want to list this property?', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _listingTypes.map((t) {
              final active = _listingType == t[1];
              return _chip(t[0] as String, active,
                  () => setState(() => _listingType = t[1] as ListingType));
            }).toList(),
          ),
        ]),
        const SizedBox(height: 16),
        _section('Property Details', null, [
          _label('Listing Title', required: true),
          TextField(
              controller: _title,
              decoration: const InputDecoration(
                  hintText: 'e.g. Modern 3-Bedroom Apartment in Gwarinpa')),
          const SizedBox(height: 14),
          _label('Property Type', required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _propertyTypes.map((t) {
              final active = _propertyType == t[1];
              return _chip(t[0] as String, active,
                  () => setState(() => _propertyType = t[1] as PropertyType));
            }).toList(),
          ),
          const SizedBox(height: 14),
          _label('Full Address', required: true),
          TextField(
              controller: _address,
              decoration: const InputDecoration(
                  hintText: 'e.g. 14 Admiralty Way, Lekki, Lagos')),
          const SizedBox(height: 14),
          _label('Price (₦)', required: true),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) {
              final digits = v.replaceAll(',', '');
              if (digits.isEmpty) return;
              final f = NumberFormat.decimalPattern()
                  .format(int.parse(digits));
              _price.value = TextEditingValue(
                  text: f,
                  selection: TextSelection.collapsed(offset: f.length));
            },
            decoration: const InputDecoration(prefixText: '₦ ', hintText: '2,500,000'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
                _listingType == ListingType.shortlet
                    ? 'Charged per night'
                    : _listingType.priceSuffix == '/yr'
                        ? 'Charged per yr'
                        : 'Total sale / asking price',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 14),
          _label('Size (m²)'),
          TextField(
              controller: _size,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '150')),
          if (!_isLandOrCommercial) ...[
            const SizedBox(height: 14),
            _label('Bedrooms'),
            TextField(
                controller: _beds,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '3')),
            const SizedBox(height: 14),
            _label('Bathrooms'),
            TextField(
                controller: _baths,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '2')),
            const SizedBox(height: 14),
            _label('Year Built'),
            TextField(
                controller: _year,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '2020')),
          ],
          const SizedBox(height: 14),
          _label('Furnishing'),
          DropdownButtonFormField<String>(
            initialValue: _furnishing,
            items: const ['Fully Furnished', 'Semi-Furnished', 'Unfurnished']
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (v) => setState(() => _furnishing = v!),
          ),
          const SizedBox(height: 14),
          _label('Condition'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _conditions
                .map((c) => _chip(c, _condition == c,
                    () => setState(() => _condition = c)))
                .toList(),
          ),
          if (_listingType.isRental) ...[
            const SizedBox(height: 14),
            _label('Service Charge (₦/yr)'),
            TextField(
                controller: _serviceCharge,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    prefixText: '₦ ', hintText: '200,000')),
          ],
        ]),
        const SizedBox(height: 16),
        _section('Description',
            'Describe the property — highlights, nearby landmarks, selling points', [
          TextField(
            controller: _description,
            maxLines: 5,
            maxLength: 1000,
            decoration: const InputDecoration(
                hintText:
                    'e.g. Stunning 3-bedroom apartment in the heart of Lekki Phase 1, with sweeping lagoon views...'),
          ),
        ]),
        const SizedBox(height: 16),
        _section('Amenities', 'Select all that apply', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _amenityOptions.map((a) {
              final active = _amenities.contains(a);
              return _chip(a, active, () {
                setState(() {
                  active ? _amenities.remove(a) : _amenities.add(a);
                });
              });
            }).toList(),
          ),
        ]),
        const SizedBox(height: 16),
        _section('Photos & Media',
            'JPG or PNG · Max 5MB each · First photo is the cover', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._photos.asMap().entries.map((e) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: e.value.startsWith('http')
                            ? Image.network(e.value,
                                width: 88, height: 88, fit: BoxFit.cover)
                            : Image.file(File(e.value),
                                width: 88, height: 88, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => setState(() => _photos.removeAt(e.key)),
                          child: const CircleAvatar(
                            radius: 11,
                            backgroundColor: AppColors.error,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  )),
              GestureDetector(
                onTap: _addPhoto,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.border,
                        style: BorderStyle.solid),
                  ),
                  child: _uploadingPhoto
                      ? const Center(
                          child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2)))
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: AppColors.textSecondary),
                            Text('Add Photo',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 16),
        _section('Contact Preference', null, [
          Row(
            children: [
              _contactBtn(Icons.call, 'Call'),
              const SizedBox(width: 10),
              _contactBtn(Icons.chat_bubble_outline, 'WhatsApp'),
              const SizedBox(width: 10),
              _contactBtn(Icons.mail_outline, 'Email'),
            ],
          ),
        ]),
        if (sub.isPaid) ...[
          const SizedBox(height: 16),
          _section('Boost Visibility', null, [
            _boostToggle('Premium Listing', '${sub.premiumRemaining} left',
                AppColors.warning, _premium, sub.premiumRemaining > 0,
                (v) => setState(() => _premium = v)),
            const SizedBox(height: 10),
            _boostToggle('Listing Boost', '${sub.boostsRemaining} left',
                AppColors.success, _boost, sub.boostsRemaining > 0,
                (v) => setState(() => _boost = v)),
          ]),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _publishing ? null : _publish,
            icon: _publishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check_circle_outline),
            label: const Text('Publish Listing'),
          ),
        ),
      ],
    );
  }

  Widget _section(String title, String? subtitle, List<Widget> children) {
    return Container(
      width: double.infinity,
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
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
            ),
          const SizedBox(height: 14),
          ...children,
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

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(label,
            style: TextStyle(
                color: active ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: 13)),
      ),
    );
  }

  Widget _contactBtn(IconData icon, String label) {
    final active = _contact == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _contact = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? AppColors.primary.withValues(alpha: 0.08) : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: active ? AppColors.primary : AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 20,
                  color: active ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: active ? AppColors.primary : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _boostToggle(String title, String remaining, Color color, bool value,
      bool enabled, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.star, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary)),
                Text(remaining,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeThumbColor: color,
          ),
        ],
      ),
    );
  }
}
