import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/services/api_client.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _first;
  late TextEditingController _last;
  late TextEditingController _email;
  late TextEditingController _phone;
  late TextEditingController _bio;
  String? _localImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<UserProvider>();
    final parts = u.name.split(' ');
    _first = TextEditingController(text: parts.isNotEmpty ? parts.first : '');
    _last = TextEditingController(
        text: parts.length > 1 ? parts.sublist(1).join(' ') : '');
    _email = TextEditingController(text: u.email);
    _phone = TextEditingController(
        text: u.phone.startsWith('0') ? u.phone.substring(1) : u.phone);
    _bio = TextEditingController(text: u.bio);
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _phone, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _localImage = picked.path);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await context.read<UserProvider>().updateProfile(
            name: '${_first.text} ${_last.text}'.trim(),
            phone: '0${_phone.text}',
            bio: _bio.text,
            imageUrl: _localImage,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            children: [
              Stack(
                children: [
                  ClipOval(
                    child: _localImage != null
                        ? Image.file(File(_localImage!),
                            width: 88, height: 88, fit: BoxFit.cover)
                        : CachedNetworkImage(
                            imageUrl: u.profileImageUrl,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorWidget: (c, _, _) => Container(
                                width: 88,
                                height: 88,
                                color: AppColors.borderLight)),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Tap the camera icon to change your profile photo',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('BRG Prime Member',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field('First Name', _first),
              _field('Last Name', _last),
              _field('Email Address', _email, icon: Icons.mail_outline),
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
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Bio',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.secondary)),
              const SizedBox(height: 6),
              TextField(
                controller: _bio,
                maxLines: 4,
                maxLength: 200,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Save Changes'),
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

  Widget _field(String label, TextEditingController c, {IconData? icon}) {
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
            decoration: InputDecoration(
                prefixIcon: icon != null ? Icon(icon) : null),
          ),
        ],
      ),
    );
  }
}
