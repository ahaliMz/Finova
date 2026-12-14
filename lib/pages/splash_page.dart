import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../src/finova_shared.dart';
import 'auth_pages.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: FinovaColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FinovaColors.emeraldVibrant.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -90,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FinovaColors.emerald.withValues(alpha: 0.08),
              ),
            ),
          ),
          SafeArea(
            top: true,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          16,
                          24,
                          bottomInset > 0 ? bottomInset + 8 : 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FinovaFadeSlide(
                              delayFactor: 0.0,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: FinovaColors.border),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x0A0F172A),
                                          blurRadius: 12,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Image.asset(
                                      'finova.png',
                                      width: 34,
                                      height: 34,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Finova',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.6,
                                        color: FinovaColors.navy,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    flex: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: FinovaColors.emeraldSoft,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'Personal Finance',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: FinovaColors.emerald,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 20),
                            FinovaFadeSlide(
                              delayFactor: 0.12,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF065F46),
                                      Color(0xFF064E3B),
                                      Color(0xFF0F172A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF064E3B).withValues(alpha: 0.25),
                                      blurRadius: 28,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.2),
                                        ),
                                      ),
                                      child: Image.asset('finova.png', fit: BoxFit.contain),
                                    ),
                                    const SizedBox(height: 22),
                                    const Text(
                                      'Track Smart, Save More',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.15,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Monitor daily cash flow, control monthly category budgets, reach savings goals, and export crisp PDF statements.',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        height: 1.5,
                                        color: Colors.white.withValues(alpha: 0.78),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    const Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _FeaturePill(icon: Iconsax.flash_1, label: 'Live Sync'),
                                        _FeaturePill(icon: Iconsax.chart_2, label: 'Analytics'),
                                        _FeaturePill(icon: Iconsax.document_text, label: 'PDF Reports'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 20),
                            const FinovaFadeSlide(
                              delayFactor: 0.22,
                              child: GoogleSignInButton(),
                            ),
                            const SizedBox(height: 12),
                            FinovaFadeSlide(
                              delayFactor: 0.28,
                              child: FinovaPrimaryButton(
                                label: 'Login with Email',
                                icon: Iconsax.login,
                                onPressed: () => openPage(context, const LoginPage()),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FinovaFadeSlide(
                              delayFactor: 0.34,
                              child: FinovaSecondaryButton(
                                label: 'Create Account',
                                icon: Iconsax.user_add,
                                onPressed: () => openPage(context, const RegisterPage()),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Center(
                              child: Text(
                                'Smart • Real-Time • Secure',
                                style: TextStyle(
                                  color: FinovaColors.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF6EE7B7)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
