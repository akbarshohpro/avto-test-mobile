import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/exam/presentation/providers/exam_providers.dart';
import 'package:avtotest/features/pro/presentation/providers/pro_providers.dart';
import 'package:avtotest/features/exam/presentation/pages/exam_page.dart';
import 'package:avtotest/features/exam/presentation/pages/ticket_list_page.dart';
import 'package:avtotest/features/info/presentation/pages/traffic_signs_page.dart';
import 'package:avtotest/features/info/presentation/pages/fines_page.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:avtotest/core/widgets/app_sidebar.dart';
import 'package:avtotest/core/widgets/exam_card.dart';
import 'package:avtotest/core/widgets/app_snackbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import 'package:avtotest/core/widgets/ad_banner_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _loadingExam = false;

  late AnimationController _staggerController;
  final List<Animation<double>> _fadeAnimations = [];
  final List<Animation<Offset>> _slideAnimations = [];

  static const int _itemCount = 7;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    for (int i = 0; i < _itemCount; i++) {
      final start = i * 0.1;
      final end = start + 0.4;
      _fadeAnimations.add(
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(
              start.clamp(0.0, 1.0),
              end.clamp(0.0, 1.0),
              curve: Curves.easeOut,
            ),
          ),
        ),
      );
      _slideAnimations.add(
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(
              start.clamp(0.0, 1.0),
              end.clamp(0.0, 1.0),
              curve: Curves.easeOut,
            ),
          ),
        ),
      );
    }
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      // Навигация теперь обрабатывается напрямую в AppSidebar
    } else if (index == 3) {
      // Навигация теперь обрабатывается напрямую в AppSidebar
    }
  }

  void _showProRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock, color: Color(0xFFFFD700)),
            const SizedBox(width: 10),
            Text(
              'home.pro_required_title'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          'home.pro_required_desc'.tr(),
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('home.cancel_button'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/pro');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('home.go_pro_button'.tr()),
          ),
        ],
      ),
    );
  }  Future<void> _startRandomExam() async {
    setState(() => _loadingExam = true);
    try {
      final questions = await ref.read(randomExam20Provider.future);
      if (mounted) {
        setState(() => _loadingExam = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExamPage(
              examTitle: 'home.exam_new_20'.tr(),
              questions: questions,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingExam = false);
        AppSnackBar.show(
          context,
          '${'common.error'.tr()}: $e',
          type: SnackBarType.error,
        );
      }
    }
  }



  Widget _buildAnimatedItem(int index, Widget child) {
    if (index >= _fadeAnimations.length) return child;
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(position: _slideAnimations[index], child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(proProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('home.title'.tr()),
            if (isPro) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFF00D4FF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'PRO',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
      drawer: AppSidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onItemSelected,
        isPro: isPro,
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
      body: _loadingExam
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'common.questions_loading'.tr(),
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  if (!isPro) _buildAnimatedItem(0, _buildProBanner()),
                  _buildAnimatedItem(
                    1,
                    ExamCard(
                      title: 'home.exam_new_20'.tr(),
                      subtitle: 'home.random_20_questions'.tr(),
                      icon: Icons.article_outlined,
                      iconColor: Colors.orange,
                      onTap: _startRandomExam,
                    ),
                  ),

                  _buildAnimatedItem(
                    2,
                    ExamCard(
                      title: 'home.exam_tickets_20'.tr(),
                      subtitle: 'home.tickets_20_desc'.tr(),
                      icon: Icons.assignment_outlined,
                      iconColor: Colors.blue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TicketListPage(
                            title: 'home.exam_tickets_20'.tr(),
                            ticketType: '20',
                          ),
                        ),
                      ),
                    ),
                  ),

                  _buildAnimatedItem(
                    3,
                    _buildProExamCard(
                      isPro: isPro,
                      title: 'home.exam_tickets_50'.tr(),
                      subtitle: 'home.tickets_50_desc'.tr(),
                      icon: Icons.layers_outlined,
                      iconColor: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TicketListPage(
                            title: 'home.exam_tickets_50'.tr(),
                            ticketType: '50',
                          ),
                        ),
                      ),
                    ),
                  ),
                  _buildAnimatedItem(
                    4,
                    ExamCard(
                      title: 'home.traffic_signs_title'.tr(),
                      subtitle: 'home.all_signs'.tr(),
                      icon: Icons.image_outlined,
                      iconColor: Colors.purple,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TrafficSignsPage(),
                        ),
                      ),
                    ),
                  ),

                  _buildAnimatedItem(
                    5,
                    ExamCard(
                      title: 'home.fines_table_title'.tr(),
                      subtitle: 'home.all_fines'.tr(),
                      icon: Icons.gavel_outlined,
                      iconColor: Colors.redAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FinesPage(),
                        ),
                      ),
                    ),
                  ),

                  _buildAnimatedItem(6, _buildPromoBanner()),
                ],
              ),
            ),
    );
  }

  Widget _buildProBanner() {
    return GestureDetector(
      onTap: () => context.push('/pro'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A1A00), Color(0xFF1A0E00)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFF00D4FF)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.workspace_premium,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'home.pro_upgrade_banner'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  Text(
                    'home.unlock_all_features'.tr(),
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFFFD700)),
          ],
        ),
      ),
    );
  }

  Widget _buildProExamCard({
    required bool isPro,
    required String title,
    String subtitle = '',
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Stack(
      children: [
        ExamCard(
          title: title,
          subtitle: subtitle,
          icon: icon,
          iconColor: isPro ? iconColor : Colors.white24,
          onTap: isPro ? onTap : _showProRequiredDialog,
        ),
        if (!isPro)
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5D4037),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D3B1E), Color(0xFF0A2814)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 28,
              ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.get_license_14_days'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4CAF50),
                  ),
                ),
                Text(
                  'home.practice_daily_desc'.tr(),
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: Color(0xFF4CAF50),
            size: 16,
          ),
        ],
      ),
    );
  }
}
