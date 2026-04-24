import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/exam/data/repositories/question_repository_impl.dart';
import 'package:avtotest/features/exam/domain/entities/question.dart';
import 'package:avtotest/features/exam/domain/repositories/question_repository.dart';

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepositoryImpl();
});

final tickets20Provider = FutureProvider<List<Ticket>>((ref) async {
  final repository = ref.watch(questionRepositoryProvider);
  return repository.loadTickets20();
});

final tickets50Provider = FutureProvider<List<Ticket>>((ref) async {
  final repository = ref.watch(questionRepositoryProvider);
  return repository.loadTickets50();
});

final randomExam20Provider = FutureProvider<List<Question>>((ref) async {
  final repository = ref.watch(questionRepositoryProvider);
  return repository.getRandomExam20();
});
