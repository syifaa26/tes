import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/privacy_policy.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kebijakan Privasi')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Kebijakan Privasi Q-Fuel', style: AppTypography.headingMedium),
        const Padding(padding: EdgeInsets.only(bottom: 8)),
        const Text('Diperbarui ${PrivacyPolicy.updatedOn}'),
        const Padding(padding: EdgeInsets.only(bottom: 16)),
        const SelectableText(
          'Pengembang: ${PrivacyPolicy.developerName}\n'
          'Email: ${PrivacyPolicy.supportEmail}',
        ),
        const Padding(padding: EdgeInsets.only(bottom: 24)),
        for (final section in PrivacyPolicy.sections)
          _PrivacySection(title: section.title, body: section.body),
      ],
    ),
  );
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({required this.title, required this.body});
  final String title, body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.headingSmall),
        const Padding(padding: EdgeInsets.only(bottom: 8)),
        SelectableText(body),
      ],
    ),
  );
}
