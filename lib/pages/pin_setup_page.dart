import 'package:flutter/material.dart';

import '../src/finova_shared.dart';

class PinSetupPage extends StatelessWidget {
  const PinSetupPage({super.key});

  void _confirmPin(BuildContext context) {
    showFinovaMessage(context, 'PIN setup completed successfully.');
    Navigator.of(context).pop();
  }

  void _cancelSetup(BuildContext context) {
    showFinovaMessage(context, 'PIN setup cancelled.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: 'Set Secure PIN',
      subtitle: 'Create a 4-digit PIN to authorize sensitive actions',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(color: FinovaColors.emerald, shape: BoxShape.circle),
              child: const Icon(Icons.lock_outline_rounded, color: Colors.white, size: 46),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Create a 4-digit PIN', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: FinovaColors.navy)),
          const SizedBox(height: 10),
          const Text('This PIN is stored locally and used to authorize sensitive transactions.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.45, color: FinovaColors.muted)),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PinDot(active: true),
              PinDot(active: false),
              PinDot(active: false),
              PinDot(active: false),
            ],
          ),
          const SizedBox(height: 28),
          const Keypad(),
          const SizedBox(height: 24),
          FinovaPrimaryButton(label: 'Confirm PIN', icon: Icons.check_rounded, onPressed: () => _confirmPin(context)),
          const SizedBox(height: 12),
          Center(child: TextButton(onPressed: () => _cancelSetup(context), child: const Text('Cancel Setup'))),
          const SizedBox(height: 14),
          const SecurityCard(
            title: 'Institutional Security',
            subtitle: 'Your PIN is encrypted locally and can later pair with fingerprint or face unlock.',
            icon: Icons.verified_outlined,
          ),
        ],
      ),
    );
  }
}
