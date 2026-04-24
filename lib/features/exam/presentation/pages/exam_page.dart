import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:avtotest/features/exam/domain/entities/question.dart';
import 'package:avtotest/core/constants/app_colors.dart';

class ExamPage extends ConsumerStatefulWidget {
  final String examTitle;
  final List<Question> questions;

  const ExamPage({
    super.key,
    this.examTitle = 'Imtihon',
    required this.questions,
  });

  @override
  ConsumerState<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends ConsumerState<ExamPage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  bool _examFinished = false;
  late PageController _pageController;
  late ScrollController _questionNavController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _questionNavController = ScrollController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _questionNavController.dispose();
    super.dispose();
  }

  void _scrollToCurrentQuestion() {
    if (!_questionNavController.hasClients) return;
    const itemWidth = 48.0;
    final scrollTo = (_currentIndex * itemWidth) -
        (MediaQuery.of(context).size.width / 2) +
        (itemWidth / 2);
    _questionNavController.animateTo(
      scrollTo.clamp(0.0, _questionNavController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _goToQuestion(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrentQuestion());
  }

  void _selectAnswer(int questionIndex, int optionIndex) {
    if (_selectedAnswers.containsKey(questionIndex)) return;

    HapticFeedback.mediumImpact();

    setState(() {
      _selectedAnswers[questionIndex] = optionIndex;
      if (questionIndex < widget.questions.length - 1) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted && _currentIndex == questionIndex) {
            _goToQuestion(questionIndex + 1);
          }
        });
      }
      if (_selectedAnswers.length == widget.questions.length) {
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted && !_examFinished) {
            HapticFeedback.heavyImpact();
            _finishExam();
          }
        });
      }
    });
  }

  void _finishExam() {
    setState(() => _examFinished = true);
  }

  String _getImageAssetPath(String imageUrl) {
    String name = imageUrl;
    if (name.endsWith('.webp')) {
      name = name.substring(0, name.length - 5);
    } else if (name.contains('.')) {
      name = name.substring(0, name.lastIndexOf('.'));
    }
    return 'assets/images/$name.png';
  }

  @override
  Widget build(BuildContext context) {
    if (_examFinished) return _buildResultScreen();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.examTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _buildSmallBadge(
                  Icons.check_circle,
                  AppColors.success,
                  "${_selectedAnswers.entries.where((e) => e.value == widget.questions[e.key].correctAnswerIndex).length}",
                ),
                const SizedBox(width: 8),
                _buildSmallBadge(
                  Icons.cancel,
                  AppColors.error,
                  "${_selectedAnswers.entries.where((e) => e.value != widget.questions[e.key].correctAnswerIndex).length}",
                ),
                const SizedBox(width: 8),
                Text(
                  '${_currentIndex + 1}/${widget.questions.length}',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / widget.questions.length,
            backgroundColor: AppColors.surface,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 3,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.questions.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrentQuestion());
              },
              itemBuilder: (context, index) {
                final question = widget.questions[index];
                final isAnswered = _selectedAnswers.containsKey(index);
                final selectedIdx = _selectedAnswers[index];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildImageSection(question),
                        if (question.imageUrl != null && question.imageUrl!.isNotEmpty)
                          const SizedBox(height: 16),
                        _buildQuestionSection(question, isAnswered, selectedIdx, index),
                      ],
                    ),
                );
              },
            ),
          ),
          _buildNavigationScroll(),
          if (_selectedAnswers.length == widget.questions.length && !_examFinished)
            _buildFinishButton(),
        ],
      ),
    );
  }

  Widget _buildImageSection(Question question) {
    if (question.imageUrl == null || question.imageUrl!.isEmpty) {
      return const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: InteractiveViewer(
        child: Image.asset(
          _getImageAssetPath(question.imageUrl!),
          fit: BoxFit.contain,
          width: double.infinity,
          errorBuilder: (context, err, stackTrace) => Container(
            height: 150,
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image, size: 32, color: Colors.white24),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionSection(Question question, bool isAnswered, int? selectedIdx, int questionIndex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white, height: 1.4)),
        const SizedBox(height: 20),
        ...List.generate(question.options.length, (index) {
          Color bgColor = AppColors.surface;
          Color borderColor = AppColors.border;
          IconData? trailingIcon;
          Color? trailingColor;

          if (isAnswered) {
            if (index == question.correctAnswerIndex) {
              bgColor = Colors.green.withValues(alpha: 0.15);
              borderColor = Colors.green;
              trailingIcon = Icons.check_circle;
              trailingColor = Colors.green;
            } else if (index == selectedIdx) {
              bgColor = Colors.red.withValues(alpha: 0.15);
              borderColor = Colors.red;
              trailingIcon = Icons.cancel;
              trailingColor = Colors.red;
            }
          }

          return GestureDetector(
            onTap: () => _selectAnswer(questionIndex, index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.border),
                    alignment: Alignment.center,
                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(question.options[index], style: const TextStyle(fontSize: 15, color: Colors.white))),
                  if (trailingIcon != null) Icon(trailingIcon, color: trailingColor, size: 22),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildNavigationScroll() {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.appBarBackground,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.only(top: 10, bottom: 14, left: 8, right: 8),
        child: SizedBox(
          height: 40,
          child: ListView.builder(
            controller: _questionNavController,
            scrollDirection: Axis.horizontal,
            itemCount: widget.questions.length,
            itemBuilder: (context, index) {
              bool isCurrent = index == _currentIndex;
              bool isAnswered = _selectedAnswers.containsKey(index);
              bool isCorrect = isAnswered &&
                  _selectedAnswers[index] ==
                      widget.questions[index].correctAnswerIndex;

              Color bgColor = isCurrent
                  ? AppColors.primary
                  : (isAnswered
                      ? (isCorrect ? Colors.green : Colors.red)
                      : AppColors.surface);

              return GestureDetector(
                onTap: () => _goToQuestion(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFinishButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _finishExam,
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: const Text('Yakunlash', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSmallBadge(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
      child: Row(children: [Icon(icon, size: 14, color: color), const SizedBox(width: 4), Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold))]),
    );
  }

  Widget _buildResultScreen() {
    int correct = _selectedAnswers.entries.where((e) => e.value == widget.questions[e.key].correctAnswerIndex).length;
    int total = widget.questions.length;
    int percentage = (correct / total * 100).round();
    bool passed = percentage >= 72;

    return Scaffold(
      appBar: AppBar(title: const Text('Natija')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('$percentage%', style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: passed ? Colors.green : Colors.red)),
              const SizedBox(height: 16),
              Text(passed ? 'Imtihondan o\'tdingiz!' : 'Imtihondan o\'tolmadingiz', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: _ResultStatCard(label: 'To\'g\'ri', value: '$correct', color: Colors.green)),
                  const SizedBox(width: 12),
                  Expanded(child: _ResultStatCard(label: 'Xato', value: '${total - correct}', color: Colors.red)),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: const Text('Bosh sahifa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultStatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(children: [Text(label, style: const TextStyle(fontSize: 14, color: Colors.white54)), const SizedBox(height: 8), Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color))]),
    );
  }
}
