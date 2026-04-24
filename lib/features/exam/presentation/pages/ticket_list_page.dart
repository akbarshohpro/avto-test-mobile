import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/exam/presentation/providers/exam_providers.dart';
import 'exam_page.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:avtotest/core/widgets/ad_banner_widget.dart';
import 'package:avtotest/features/pro/presentation/providers/pro_providers.dart';
import 'package:go_router/go_router.dart';

class TicketListPage extends ConsumerWidget {
  final String title;
  final String ticketType; // '20' or '50'

  const TicketListPage({
    super.key,
    required this.title,
    required this.ticketType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(proProvider);
    final ticketsAsync = ticketType == '50' 
        ? ref.watch(tickets50Provider) 
        : ref.watch(tickets20Provider);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
      body: ticketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text('exam.loading_error'.tr(), style: const TextStyle(color: Colors.white70)),
              Text('$err', style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ),
        data: (tickets) => _buildTicketGrid(context, tickets, isPro),
      ),
    );
  }

  Widget _buildTicketGrid(BuildContext context, List<dynamic> tickets, bool isPro) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'exam.tickets_count'.tr(args: [tickets.length.toString()]),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.0,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                
                // Logic: for '20' type, first 20 tickets are free. For '50' type, all require PRO.
                final bool isLocked = !isPro && 
                    (ticketType == '50' || ticket.id > 20);

                return _TicketCard(
                  ticketNumber: ticket.id,
                  questionCount: ticket.questions.length,
                  isLocked: isLocked,
                  onTap: isLocked 
                    ? () => _showProRequiredDialog(context)
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ExamPage(
                              examTitle: 'exam.ticket_title'.tr(args: [ticket.id.toString()]),
                              questions: ticket.questions,
                            ),
                          ),
                        );
                      },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showProRequiredDialog(BuildContext context) {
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
  }
}

class _TicketCard extends StatelessWidget {
  final int ticketNumber;
  final int questionCount;
  final bool isLocked;
  final VoidCallback onTap;

  const _TicketCard({
    required this.ticketNumber,
    required this.questionCount,
    this.isLocked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isLocked 
                  ? Colors.white10 
                  : AppColors.primary.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Opacity(
                  opacity: isLocked ? 0.3 : 1.0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$ticketNumber',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'exam.questions_count'.tr(args: [questionCount.toString()]),
                        style: const TextStyle(fontSize: 11, color: Colors.white38),
                      ),
                    ],
                  ),
                ),
              ),
              if (isLocked)
                const Positioned(
                  right: 8,
                  top: 8,
                  child: Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: Color(0xFFFFD700),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
