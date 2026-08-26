import 'package:flutter/material.dart';
import '../src/finova_shared.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: title,
      subtitle: description,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.construction_outlined, size: 56, color: FinovaColors.emerald),
              const SizedBox(height: 16),
              const Text('Page scaffold ready', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: FinovaColors.navy)),
              const SizedBox(height: 8),
              Text(description, textAlign: TextAlign.center, style: const TextStyle(color: FinovaColors.muted, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}
