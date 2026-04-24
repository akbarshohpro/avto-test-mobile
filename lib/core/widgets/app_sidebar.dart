import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_providers.dart';
import 'package:avtotest/features/info/presentation/pages/traffic_signs_page.dart';
import 'package:avtotest/features/info/presentation/pages/fines_page.dart';
import 'package:avtotest/features/pro/presentation/pages/pro_page.dart';
import 'package:avtotest/features/settings/presentation/pages/privacy_policy_page.dart';
import 'package:avtotest/features/settings/presentation/pages/support_page.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';

class AppSidebar extends ConsumerWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final bool isPro;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.isPro = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Drawer(
      backgroundColor: const Color(0xFF060E1C),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0D2137), Color(0xFF060E1C)],
                ),
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: AppColors.surface,
                          child: const Icon(
                            Icons.directions_car,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'AvtoTest',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '👤 ${user.username}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  if (isPro) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]), borderRadius: BorderRadius.circular(12)),
                      child: const Text('⭐ PRO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),

            _SidebarItem(
              icon: Icons.dashboard_outlined,
              label: 'sidebar.home'.tr(),
              isSelected: selectedIndex == 0,
              onTap: () {
                context.pop();
                onItemSelected(0);
              },
            ),
            _SidebarItem(
              icon: Icons.info_outline,
              label: 'sidebar.traffic_signs'.tr(),
              isSelected: selectedIndex == 1,
              onTap: () {
                context.pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TrafficSignsPage()),
                );
                onItemSelected(1);
              },
            ),
            _SidebarItem(
              icon: Icons.gavel_outlined,
              label: 'sidebar.fines'.tr(),
              isSelected: selectedIndex == 3,
              onTap: () {
                context.pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FinesPage()),
                );
                onItemSelected(3);
              },
            ),
            _SidebarItem(
              icon: Icons.workspace_premium,
              label: 'sidebar.pro_mode'.tr(),
              isSelected: selectedIndex == 5,
              onTap: () {
                context.pop();
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProPage()));
                onItemSelected(5);
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(color: AppColors.border, height: 32),
            ),

            _SidebarItem(
              icon: Icons.security,
              label: 'sidebar.privacy_policy'.tr(),
              isSelected: false,
              onTap: () {
                context.pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PrivacyPolicyPage(),
                  ),
                );
              },
            ),
            _SidebarItem(
              icon: Icons.contact_support,
              label: 'sidebar.support'.tr(),
              isSelected: false,
              onTap: () {
                context.pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),

            const Spacer(),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1A2E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.language,
                  color: Colors.white54,
                  size: 22,
                ),
                title: Text(
                  'sidebar.change_language'.tr(),
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
                dense: true,
                onTap: () {
                  final newLang = context.locale.languageCode == 'uz'
                      ? 'ru'
                      : 'uz';
                  context.setLocale(Locale(newLang));
                  ref.read(authProvider.notifier).setLanguage(newLang);
                  context.pop();
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                  size: 22,
                ),
                title: Text(
                  'common.logout'.tr(),
                  style: const TextStyle(color: Colors.redAccent, fontSize: 15),
                ),
                dense: true,
                onTap: () {
                  ref.read(authProvider.notifier).logout();
                  context.pop();
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : Colors.white54,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : Colors.white54,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
        dense: true,
      ),
    );
  }
}
