import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/models/property.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();
  List<XFile> _selectedImages = [];

  // Listing type
  ListingType _listingType = ListingType.rent;

  // Property type
  PropertyType _propertyType = PropertyType.apartment;

  // Form controllers
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _addressController = TextEditingController();
  final _descController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _sizeController = TextEditingController();
  final _yearBuiltController = TextEditingController();
  final _tenureController = TextEditingController();
  final _serviceChargeController = TextEditingController();

  // Furnishing
  String _furnishingStatus = 'Unfurnished';
  final _furnishingOptions = ['Unfurnished', 'Semi-furnished', 'Fully Furnished'];

  // Condition
  String _propertyCondition = 'New';
  final _conditionOptions = ['New', 'Renovated', 'Well-maintained', 'Need Repairs'];

  // Amenities
  final Set<String> _amenities = {};
  static const _allAmenities = [
    'Swimming Pool', 'Gym', 'Generator', 'Security', 'CCTV',
    'Parking', 'Boys Quarters', 'Elevator', 'Water Treatment',
    'Internet / Fibre', 'Air Conditioning', 'Prepaid Meter',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _descController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _sizeController.dispose();
    _yearBuiltController.dispose();
    _tenureController.dispose();
    _serviceChargeController.dispose();
    super.dispose();
  }

  String get _priceSuffix {
    switch (_listingType) {
      case ListingType.rent:
      case ListingType.lease:
      case ListingType.commercialRent:
        return '/yr';
      case ListingType.shortlet:
        return '/night';
      default:
        return '';
    }
  }

  String get _priceHint {
    switch (_listingType) {
      case ListingType.rent:      return 'e.g. 2,500,000  (annual rent)';
      case ListingType.sale:      return 'e.g. 120,000,000 (asking price)';
      case ListingType.lease:     return 'e.g. 3,000,000  (annual lease)';
      case ListingType.shortlet:  return 'e.g. 150,000  (per night)';
      case ListingType.commercialRent: return 'e.g. 12,000,000  (per annum)';
      case ListingType.commercialSale: return 'e.g. 250,000,000 (asking price)';
      case ListingType.land:      return 'e.g. 85,000,000 (asking price)';
      case ListingType.landLease: return 'e.g. 5,000,000 (per annum)';
      case ListingType.jointVenture: return 'Negotiable / Specify terms';
    }
  }

  bool get _showBedBath =>
      _listingType != ListingType.land &&
      _listingType != ListingType.landLease &&
      _listingType != ListingType.jointVenture &&
      _propertyType != PropertyType.land &&
      _propertyType != PropertyType.commercial;

  void _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
        if (_selectedImages.length > 10) {
          _selectedImages = _selectedImages.sublist(0, 10);
        }
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);
      
      final property = Property(
        id: const Uuid().v4(),
        title: _titleController.text,
        address: _addressController.text,
        description: _descController.text,
        price: double.parse(_priceController.text.replaceAll(',', '')),
        listingType: _listingType,
        propertyType: _propertyType,
        bedrooms: _showBedBath ? int.parse(_bedroomsController.text.isEmpty ? '0' : _bedroomsController.text) : 0,
        bathrooms: _showBedBath ? int.parse(_bathroomsController.text.isEmpty ? '1' : _bathroomsController.text) : 0,
        size: _sizeController.text.isNotEmpty ? double.tryParse(_sizeController.text) : null,
        yearBuilt: _yearBuiltController.text.isNotEmpty ? int.tryParse(_yearBuiltController.text) : null,
        furnishingStatus: _furnishingStatus,
        propertyCondition: _propertyCondition,
        amenities: _amenities.toList(),
        images: _selectedImages.map((e) => e.path).toList(), // In a real app, these would be uploaded URLs
        createdAt: DateTime.now(),
        isRecentlyPosted: true,
        isVerified: false,
      );

      await propertyProvider.addListing(property);

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Listing published successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error publishing listing: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add New Listing',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Save Draft',
              style: TextStyle(
                color: AppColors.white.withOpacity(0.85),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── LISTING TYPE ────────────────────────────────────────────
              _SectionCard(
                title: 'Listing Type',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What are you doing with this property?',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ListingType.values.map((type) {
                        final selected = _listingType == type;
                        return GestureDetector(
                          onTap: () => setState(() => _listingType = type),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primary : AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: Text(
                              type.displayName,
                              style: TextStyle(
                                color: selected ? AppColors.white : AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── PROPERTY DETAILS ────────────────────────────────────────
              _SectionCard(
                title: 'Property Details',
                child: Column(
                  children: [
                    _FormField(
                      label: 'Property Title',
                      hint: 'e.g. Luxury 3 Bedroom Apartment, Lekki',
                      controller: _titleController,
                      validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Property Type chips
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Property Type',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PropertyType.values.map((type) {
                        final sel = _propertyType == type;
                        return ChoiceChip(
                          label: Text(type.displayName),
                          selected: sel,
                          onSelected: (_) => setState(() => _propertyType = type),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: sel ? AppColors.white : AppColors.textPrimary,
                            fontSize: 12,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    _FormField(
                      label: 'Address / Location',
                      hint: 'e.g. 12 Admiralty Way, Lekki Phase 1, Lagos',
                      controller: _addressController,
                      validator: (v) => v == null || v.isEmpty ? 'Address is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Price row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _FormField(
                            label: 'Price (₦)',
                            hint: _priceHint,
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (v) => v == null || v.isEmpty ? 'Price is required' : null,
                          ),
                        ),
                        if (_priceSuffix.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              ),
                              child: Text(
                                _priceSuffix,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Size
                    _FormField(
                      label: 'Size (sqm) — optional',
                      hint: 'e.g. 250',
                      controller: _sizeController,
                      keyboardType: TextInputType.number,
                    ),

                    // Bed / Bath (hide for land / commercial)
                    if (_showBedBath) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _FormField(
                              label: 'Bedrooms',
                              hint: '3',
                              controller: _bedroomsController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _FormField(
                              label: 'Bathrooms',
                              hint: '2',
                              controller: _bathroomsController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _FormField(
                            label: 'Year Built',
                            hint: 'e.g. 2022',
                            controller: _yearBuiltController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Furnishing',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _furnishingStatus,
                                    isExpanded: true,
                                    icon: const Icon(Icons.keyboard_arrow_down),
                                    onChanged: (v) =>
                                        setState(() => _furnishingStatus = v!),
                                    items: _furnishingOptions
                                        .map((o) => DropdownMenuItem(
                                              value: o,
                                              child: Text(o,
                                                  style: const TextStyle(fontSize: 14)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    if (_listingType.isRental) ...[
                      const SizedBox(height: 16),
                      _FormField(
                        label: 'Service Charge (₦) — optional',
                        hint: 'e.g. 500,000 per annum',
                        controller: _serviceChargeController,
                        keyboardType: TextInputType.number,
                      ),
                    ],

                    if (_listingType.isSale) ...[
                      const SizedBox(height: 16),
                      _FormField(
                        label: 'Property Tenure / Title',
                        hint: 'e.g. Governor\'s Consent, C of O, Freehold',
                        controller: _tenureController,
                      ),
                    ],

                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Property Condition',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _conditionOptions.map((c) {
                            final sel = _propertyCondition == c;
                            return ChoiceChip(
                              label: Text(c),
                              selected: sel,
                              onSelected: (_) => setState(() => _propertyCondition = c),
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: sel ? AppColors.white : AppColors.textPrimary,
                                fontSize: 12,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── DESCRIPTION ─────────────────────────────────────────────
              _SectionCard(
                title: 'Description',
                child: _FormField(
                  label: 'Describe the property',
                  hint: 'Highlight key features, recent renovations, proximity to landmarks, etc.',
                  controller: _descController,
                  maxLines: 5,
                  validator: (v) => v == null || v.isEmpty ? 'Description is required' : null,
                ),
              ),

              const SizedBox(height: 16),

              // ── AMENITIES ───────────────────────────────────────────────
              _SectionCard(
                title: 'Amenities & Features',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select all that apply',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allAmenities.map((a) {
                        final sel = _amenities.contains(a);
                        return FilterChip(
                          label: Text(a),
                          selected: sel,
                          onSelected: (v) => setState(() {
                            v ? _amenities.add(a) : _amenities.remove(a);
                          }),
                          selectedColor: AppColors.secondary.withOpacity(0.12),
                          checkmarkColor: AppColors.secondary,
                          labelStyle: TextStyle(
                            color: sel ? AppColors.secondary : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: sel ? AppColors.secondary : AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── MEDIA SECTION ───────────────────────────────────────────
              _SectionCard(
                title: 'Photos & Media',
                child: Column(
                  children: [
                    if (_selectedImages.isNotEmpty) ...[
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedImages.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(_selectedImages[index].path),
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.4),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                size: 36, color: AppColors.primary.withOpacity(0.7)),
                            const SizedBox(height: 8),
                            Text(
                              _selectedImages.isEmpty ? 'Tap to upload photos' : 'Add more photos',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'JPG, PNG — ${_selectedImages.length}/10 photos',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── SUBMIT ───────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Publish Listing',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable section card ─────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ── Reusable form field ───────────────────────────────────────────────────────
class _FormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final int maxLines;

  const _FormField({
    required this.label,
    required this.hint,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.textLight),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
