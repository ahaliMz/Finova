import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../src/finova_shared.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: 'Privacy Policy',
      subtitle: 'How Finova handles & protects your data',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: const [
          FinovaFadeSlide(
            delayFactor: 0.0,
            child: _PolicyHeroCard(),
          ),
          SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.08,
            child: _PolicySectionCard(
              icon: Iconsax.document_text,
              color: Color(0xFF2563EB),
              title: '1. Information We Collect',
              body:
                  'Finova stores only the information you actively provide: your authentication details (name, email), financial records (income, expenses, categories, notes), monthly category budgets, savings goals, and optional profile fields (phone, occupation, city, bio).',
            ),
          ),
          SizedBox(height: 12),
          FinovaFadeSlide(
            delayFactor: 0.14,
            child: _PolicySectionCard(
              icon: Iconsax.shield_tick,
              color: FinovaColors.emeraldVibrant,
              title: '2. Cloud Storage & Isolation',
              body:
                  'All personal records are stored in Firebase Realtime Database strictly scoped under your authenticated user ID (users/{uid}). Database security rules prevent any other user from reading or modifying your financial data.',
            ),
          ),
          SizedBox(height: 12),
          FinovaFadeSlide(
            delayFactor: 0.20,
            child: _PolicySectionCard(
              icon: Iconsax.trash,
              color: FinovaColors.danger,
              title: '3. Full Data Control & Deletion',
              body:
                  'You remain in full control of your data at all times. You can edit or delete individual transactions, remove all income or all expense entries, or wipe your entire financial history from the Income/Expense Dashboard or Settings.',
            ),
          ),
          SizedBox(height: 12),
          FinovaFadeSlide(
            delayFactor: 0.26,
            child: _PolicySectionCard(
              icon: Iconsax.document_download,
              color: Color(0xFFF97316),
              title: '4. PDF Reports & Sharing',
              body:
                  'Monthly PDF statements are generated directly on your device from your synced transactions. Finova never uploads your exported PDF files to third-party servers unless you explicitly choose to share them via WhatsApp, Email, or another app.',
            ),
          ),
          SizedBox(height: 12),
          FinovaFadeSlide(
            delayFactor: 0.32,
            child: _PolicySectionCard(
              icon: Iconsax.lock_1,
              color: Color(0xFF8B5CF6),
              title: '5. Authentication & Third Parties',
              body:
                  'Sign-in is powered by Firebase Authentication and Google OAuth. Finova does not sell, rent, or share your financial records with advertisers or data brokers.',
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyHeroCard extends StatelessWidget {
  const _PolicyHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FinovaColors.emerald, Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Iconsax.verify, color: Color(0xFF6EE7B7), size: 24),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Privacy Comes First',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Private by design · User-owned records · Instant deletion',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white70,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySectionCard extends StatelessWidget {
  const _PolicySectionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: FinovaColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: FinovaColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: FinovaColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
