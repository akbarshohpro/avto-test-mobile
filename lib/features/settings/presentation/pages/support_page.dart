import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('support_text.title'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 80, color: AppColors.primary),
            const SizedBox(height: 24),
            Text(
              'support_text.header'.tr(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              'support_text.subtitle'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 48),
            _SupportButton(
              icon: Icons.telegram,
              label: 'support_text.telegram_label'.tr(),
              subtitle: '@INVESSTOR_UZ',
              onTap: () => launchUrlString('https://t.me/INVESSTOR_UZ'),
              color: const Color(0xFF24A1DE),
            ),
            const SizedBox(height: 16),
            _SupportButton(
              icon: Icons.email,
              label: 'support_text.email_label'.tr(),
              subtitle: 'support@avtotest.pro',
              onTap: () => launchUrlString('mailto:support@avtotest.pro'),
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            _SupportButton(
              icon: Icons.phone,
              label: 'support_text.phone_label'.tr(),
              subtitle: '+998 91 477 23 77',
              onTap: () => launchUrlString('tel:+998914772377'),
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const _SupportButton({required this.icon, required this.label, required this.subtitle, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: ListTile(
        onTap: onTap,
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 24)),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 13)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white24),
      ),
    );
  }
}
