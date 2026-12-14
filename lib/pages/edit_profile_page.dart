import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _occupationController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {}
    final profile = context.read<TransactionProvider>().profile;

    _nameController = TextEditingController(
      text: (user?.displayName?.trim().isNotEmpty ?? false)
          ? user!.displayName!
          : (profile['name'] ?? ''),
    );
    _phoneController = TextEditingController(text: profile['phone'] ?? '');
    _occupationController =
        TextEditingController(text: profile['occupation'] ?? '');
    _cityController = TextEditingController(text: profile['city'] ?? '');
    _bioController = TextEditingController(text: profile['bio'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _occupationController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showFinovaMessage(context, 'Full name cannot be empty.');
      return;
    }

    setState(() => _saving = true);
    try {
      final provider = context.read<TransactionProvider>();
      User? user;
      try {
        user = FirebaseAuth.instance.currentUser;
      } catch (_) {}

      await user?.updateDisplayName(name);
      try {
        await user?.reload();
      } catch (_) {}

      await provider.updateProfile({
        'name': name,
        'phone': _phoneController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'city': _cityController.text.trim(),
        'bio': _bioController.text.trim(),
      });

      if (!mounted) return;
      showFinovaMessage(context, 'Profile updated successfully.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not update profile: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String email = '';
    try {
      email = FirebaseAuth.instance.currentUser?.email ?? '';
    } catch (_) {}

    return FinovaScaffold(
      title: 'Edit Profile',
      subtitle: 'Update your personal information',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (email.isNotEmpty)
            FinovaFadeSlide(
              delayFactor: 0.0,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: FinovaColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: FinovaColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Iconsax.sms,
                        size: 18,
                        color: FinovaColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account Email',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: FinovaColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: FinovaColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.06,
            child: FinovaInputField(
              label: 'Full Name',
              hintText: 'Enter your full name',
              prefix: const Icon(Iconsax.user),
              controller: _nameController,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.12,
            child: FinovaInputField(
              label: 'Phone Number',
              hintText: '+880 1XXX-XXXXXX',
              prefix: const Icon(Iconsax.mobile),
              keyboardType: TextInputType.phone,
              controller: _phoneController,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.18,
            child: FinovaInputField(
              label: 'Occupation / Profession',
              hintText: 'e.g. Software Engineer, Student, Business',
              prefix: const Icon(Iconsax.teacher),
              controller: _occupationController,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.24,
            child: FinovaInputField(
              label: 'City / Location',
              hintText: 'e.g. Dhaka, Bangladesh',
              prefix: const Icon(Iconsax.global),
              controller: _cityController,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.30,
            child: FinovaInputField(
              label: 'Bio / Financial Motto',
              hintText: 'e.g. Saving 25% monthly for long-term goals',
              prefix: const Icon(Iconsax.note_text),
              maxLines: 3,
              controller: _bioController,
            ),
          ),
          const SizedBox(height: 22),
          FinovaFadeSlide(
            delayFactor: 0.36,
            child: FinovaPrimaryButton(
              label: _saving ? 'Saving Profile...' : 'Save Profile',
              icon: Iconsax.tick_circle,
              onPressed: _saving ? () {} : _saveProfile,
            ),
          ),
        ],
      ),
    );
  }
}
