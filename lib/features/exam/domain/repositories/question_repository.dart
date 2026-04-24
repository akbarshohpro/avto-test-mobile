import 'package:avtotest/features/exam/domain/entities/question.dart';

abstract class QuestionRepository {
  Future<List<Ticket>> loadTickets20();
  Future<List<Ticket>> loadTickets50();
  Future<List<Question>> getRandomExam20();
}
