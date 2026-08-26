import 'package:flutter/material.dart';
import '../src/finova_shared.dart';
import 'auth_pages.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF8FAFC), Color(0xFFE9F2ED)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('finova.png', width: 48, height: 48, fit: BoxFit.contain),
                    const SizedBox(width: 12),
                    const Text('Finova', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: FinovaColors.navy)),
                  ],
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white),
                    boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 24, offset: Offset(0, 12))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset('finova.png', width: 64, height: 64, fit: BoxFit.contain),
                      const SizedBox(height: 20),
                      const Text(
                        'Track Smart, Save More',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: FinovaColors.navy, height: 1.1),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Track budgets, monitor spending, and achieve your financial goals with ease.',
                        style: TextStyle(fontSize: 13, height: 1.4, color: FinovaColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const GoogleSignInButton(),
                const SizedBox(height: 12),
                FinovaPrimaryButton(label: 'Login with Email', icon: Icons.login_rounded, onPressed: () => openPage(context, const LoginPage())),
                const SizedBox(height: 12),
                FinovaSecondaryButton(label: 'Create Account', icon: Icons.person_add_alt_1_rounded, onPressed: () => openPage(context, const RegisterPage())),
                const Spacer(),
                const Center(child: Text('Modern • Minimal • Professional • Premium', style: TextStyle(color: FinovaColors.muted, fontSize: 12))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// end
