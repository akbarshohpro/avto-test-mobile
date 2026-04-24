import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:avtotest/features/exam/domain/entities/question.dart';
import 'package:avtotest/features/exam/domain/repositories/question_repository.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  List<Ticket>? _tickets20;
  List<Ticket>? _tickets50;

  @override
  Future<List<Ticket>> loadTickets20() async {
    if (_tickets20 != null) return _tickets20!;
    final jsonStr = await rootBundle.loadString('assets/data/tickets20.json');
    final List<dynamic> list = json.decode(jsonStr);
    _tickets20 = list
        .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
        .toList();
    return _tickets20!;
  }

  @override
  Future<List<Ticket>> loadTickets50() async {
    if (_tickets50 != null) return _tickets50!;
    final jsonStr = await rootBundle.loadString('assets/data/tickets50.json');
    final List<dynamic> list = json.decode(jsonStr);
    _tickets50 = list
        .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
        .toList();
    return _tickets50!;
  }

  @override
  Future<List<Question>> getRandomExam20() async {
    final tickets = await loadTickets20();
    final allQuestions = tickets.expand((t) => t.questions).toList();
    allQuestions.shuffle();
    return allQuestions.take(20).toList();
  }
}
