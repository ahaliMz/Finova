import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../src/finova_shared.dart';
import 'edit_profile_page.dart';
import 'privacy_policy_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  User? _safeCurrentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _refreshUser() async {
    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _sendPasswordReset(String email) async {
    if (email.isEmpty) {
      showFinovaMessage(context, 'No email address associated with this account.');
      return;
    }
    try {
      await AuthService().sendPasswordReset(email);
      if (!mounted) return;
      showFinovaMessage(context, 'Password reset email sent to $email');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, e.toString());
    }
  }

  Future<void> _handleEmailVerification(User? user) async {
    if (user == null) return;
    await _refreshUser();
    final refreshed = _safeCurrentUser();
    if (refreshed == null) return;
    if (refreshed.emailVerified) {
      if (!mounted) return;
      showFinovaMessage(context, 'Your email is already verified.');
      return;
    }
    try {
      await refreshed.sendEmailVerification();
      if (!mounted) return;
      showFinovaMessage(context, 'Verification email sent to ${refreshed.email}.');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not send verification email: $e');
    }
  }

  Future<void> _confirmResetAllData() async {
    final provider = context.read<TransactionProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Reset All Financial Data?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Are you sure you want to permanently delete all income, expenses, monthly budgets, and savings goals?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete All',
              style: TextStyle(color: FinovaColors.danger, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await provider.clearAllData();
      if (!mounted) return;
      showFinovaMessage(context, 'All financial data has been deleted.');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not clear data: $e');
    }
  }

  void _showNotificationsInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Budget Alerts', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Over-budget indicators appear automatically in the Budgets screen whenever your monthly category spending exceeds its limit.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _safeCurrentUser();
    final profile = context.watch<TransactionProvider>().profile;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : ((profile['name']?.trim().isNotEmpty ?? false)
            ? profile['name']!
            : 'Finova User');
    final email = user?.email ?? '';
    final occupation = profile['occupation']?.trim() ?? '';
    final city = profile['city']?.trim() ?? '';
    final phone = profile['phone']?.trim() ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'F';
    final verified = user?.emailVerified == true;

    final metaParts = [
      if (occupation.isNotEmpty) occupation,
      if (city.isNotEmpty) city,
      if (phone.isNotEmpty) phone,
    ];

    return FinovaScaffold(
      title: 'Settings',
      subtitle: 'Profile, security & preferences',
      showBack: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 114),
        children: [
          FinovaFadeSlide(
            delayFactor: 0.0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [FinovaColors.emerald, Color(0xFF0F172A)],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: FinovaColors.emerald.withValues(alpha: 0.24),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.16),
                      border: Border.all(
                        color: const Color(0xFF6EE7B7).withValues(alpha: 0.6),
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(email, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.78))),
                        ],
                        if (metaParts.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.72)),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                verified ? Iconsax.verify : Iconsax.warning_2,
                                size: 13,
                                color: verified ? const Color(0xFF6EE7B7) : Colors.amberAccent,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                verified ? 'Verified' : 'Not verified',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          FinovaFadeSlide(
            delayFactor: 0.08,
            child: _SectionCard(
              title: 'Account',
              children: [
                _SettingRow(
                  icon: Iconsax.user_edit,
                  iconColor: const Color(0xFF2563EB),
                  title: 'Edit Profile',
                  subtitle: 'Name, phone, occupation, city & bio',
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EditProfilePage()),
                    );
                    await _refreshUser();
                  },
                ),
                const Divider(height: 26),
                _SettingRow(
                  icon: Iconsax.lock_1,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'Change Password',
                  subtitle: 'Send password reset email',
                  onTap: () => _sendPasswordReset(email),
                ),
                const Divider(height: 26),
                _SettingRow(
                  icon: Iconsax.sms_tracking,
                  iconColor: FinovaColors.emeraldVibrant,
                  title: 'Verify Email',
                  subtitle: verified
                      ? 'Already verified'
                      : 'Send verification email or refresh',
                  onTap: () => _handleEmailVerification(user),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.14,
            child: _SectionCard(
              title: 'Preferences & Data',
              children: [
                _SettingRow(
                  icon: Iconsax.global,
                  iconColor: const Color(0xFFF59E0B),
                  title: 'Currency',
                  subtitle: 'BDT (৳) — Bangladeshi Taka',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: FinovaColors.navySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('৳ BDT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
                  ),
                ),
                const Divider(height: 26),
                _SettingRow(
                  icon: Iconsax.notification,
                  iconColor: const Color(0xFFF97316),
                  title: 'Notifications',
                  subtitle: 'Budget alerts & reminders',
                  onTap: _showNotificationsInfo,
                ),
                const Divider(height: 26),
                _SettingRow(
                  icon: Iconsax.trash,
                  iconColor: FinovaColors.danger,
                  title: 'Reset Financial Data',
                  subtitle: 'Delete all income, expenses, budgets & goals',
                  onTap: _confirmResetAllData,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.20,
            child: _SectionCard(
              title: 'About',
              children: [
                _SettingRow(
                  icon: Iconsax.info_circle,
                  iconColor: const Color(0xFF0EA5E9),
                  title: 'App Version',
                  subtitle: 'Finova Personal Finance',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: FinovaColors.emeraldSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('v1.0.0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: FinovaColors.emerald)),
                  ),
                ),
                const Divider(height: 26),
                _SettingRow(
                  icon: Iconsax.shield_tick,
                  iconColor: FinovaColors.emerald,
                  title: 'Privacy Policy',
                  subtitle: 'Data collection, protection & your rights',
                  onTap: () => openPage(context, const PrivacyPolicyPage()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          FinovaFadeSlide(
            delayFactor: 0.26,
            child: FinovaPrimaryButton(
              label: 'Sign Out',
              icon: Iconsax.logout,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.w800)),
                    content: const Text('You will need to log in again.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sign Out', style: TextStyle(color: FinovaColors.danger)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await AuthService().signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: FinovaColors.muted,
              letterSpacing: 1.1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FinovaColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x050F172A),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return FinovaPressScale(
      onTap: onTap,
      scaleDown: 0.985,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: FinovaColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: FinovaColors.muted)),
              ],
            ),
          ),
          trailing ?? const Icon(Iconsax.arrow_right_3, size: 18, color: FinovaColors.muted),
        ],
      ),
    );
  }
}
