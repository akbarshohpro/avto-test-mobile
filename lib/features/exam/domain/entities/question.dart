class Question {
  final int id;
  final String text;
  final String? imageUrl;
  final List<String> options;
  final int correctAnswerIndex;
  final String? explanation;
  final String? topic;

  const Question({
    required this.id,
    required this.text,
    this.imageUrl,
    required this.options,
    required this.correctAnswerIndex,
    this.explanation,
    this.topic,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int,
      text: json['question'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      options: (json['answers'] as List<dynamic>).cast<String>(),
      correctAnswerIndex: json['correctAnswer'] as int? ?? 0,
      explanation: json['explanation'] as String?,
      topic: json['topic']?.toString(),
    );
  }
}

class Ticket {
  final int id;
  final List<Question> questions;

  const Ticket({
    required this.id,
    required this.questions,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['ticketId'] as int,
      questions: (json['questions'] as List<dynamic>)
          .map((q) => Question.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}
