import 'package:flutter/material.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('privacy_policy_text.title'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'privacy_policy_text.title'.tr(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'privacy_policy_text.last_update'.tr(),
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'privacy_policy_text.section_1_title'.tr(),
              content: 'privacy_policy_text.section_1_content'.tr(),
            ),
            _Section(
              title: 'privacy_policy_text.section_2_title'.tr(),
              content: 'privacy_policy_text.section_2_content'.tr(),
            ),
            _Section(
              title: 'privacy_policy_text.section_3_title'.tr(),
              content: 'privacy_policy_text.section_3_content'.tr(),
            ),
            _Section(
              title: 'privacy_policy_text.section_4_title'.tr(),
              content: 'privacy_policy_text.section_4_content'.tr(),
            ),
            _Section(
              title: 'privacy_policy_text.section_5_title'.tr(),
              content: 'privacy_policy_text.section_5_content'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;

  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.5)),
        ],
      ),
    );
  }
}
