import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../src/finova_shared.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Finova User';
    final email = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'F';

    return FinovaScaffold(
      title: 'Settings',
      subtitle: 'Profile, security, and preferences',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          // ─── Profile header ───
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [FinovaColors.emerald, Color(0xFF123B67)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(initial, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(email, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75))),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          user?.emailVerified == true ? 'Verified' : 'Not verified',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ─── Account section ───
          _SectionCard(
            title: 'Account',
            children: [
              _SettingRow(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                subtitle: 'Update name and display info',
                onTap: () => _showEditNameDialog(context, user),
              ),
              const Divider(height: 28),
              _SettingRow(
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
                subtitle: 'Send password reset email',
                onTap: () async {
                  if (email.isNotEmpty) {
                    await AuthService().sendPasswordReset(email);
                    if (!context.mounted) return;
                    showFinovaMessage(context, 'Password reset email sent to $email');
                  }
                },
              ),
              const Divider(height: 28),
              _SettingRow(
                icon: Icons.verified_user_outlined,
                title: 'Verify Email',
                subtitle: user?.emailVerified == true ? 'Already verified' : 'Send verification email',
                onTap: () async {
                  if (user != null && !user.emailVerified) {
                    await user.sendEmailVerification();
                    if (!context.mounted) return;
                    showFinovaMessage(context, 'Verification email sent!');
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ─── Preferences section ───
          _SectionCard(
            title: 'Preferences',
            children: [
              _SettingRow(
                icon: Icons.language_rounded,
                title: 'Currency',
                subtitle: 'BDT (৳) — Bangladeshi Taka',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FinovaColors.navySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('৳ BDT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
                ),
              ),
              const Divider(height: 28),
              _SettingRow(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Budget alerts and reminders',
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ─── About section ───
          _SectionCard(
            title: 'About',
            children: [
              _SettingRow(
                icon: Icons.info_outline_rounded,
                title: 'App Version',
                subtitle: 'Finova v1.0.0',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FinovaColors.emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('v1.0.0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: FinovaColors.emerald)),
                ),
              ),
              const Divider(height: 28),
              _SettingRow(
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                subtitle: 'How your data is handled',
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ─── Sign-out button ───
          FinovaPrimaryButton(
            label: 'Sign Out',
            icon: Icons.logout_rounded,
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.w800)),
                  content: const Text('You will need to log in again.'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, User? user) {
    final controller = TextEditingController(text: user?.displayName ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Name', style: TextStyle(fontWeight: FontWeight.w800)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Your name',
            filled: true,
            fillColor: FinovaColors.navySoft,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await user?.updateDisplayName(name);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                showFinovaMessage(ctx, 'Name updated to "$name"');
              }
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ── Section wrapper ──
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
          child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: FinovaColors.muted, letterSpacing: 1.2)),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

// ── Single setting row ──
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.title, required this.subtitle, this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: FinovaColors.navySoft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: FinovaColors.navy, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: FinovaColors.muted)),
              ],
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right_rounded, color: FinovaColors.muted),
        ],
      ),
    );
  }
}
