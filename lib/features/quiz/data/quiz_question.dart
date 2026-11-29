class QuizQuestion {
  final String question;
  final String correctAnswer;
  final List<String> options;

  const QuizQuestion({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    String decode(dynamic value) => Uri.decodeComponent(value as String);

    final correct = decode(map['correct_answer']);
    final incorrect = (map['incorrect_answers'] as List)
        .map((answer) => decode(answer))
        .toList();
    final options = [...incorrect, correct]..shuffle();

    return QuizQuestion(
      question: decode(map['question']),
      correctAnswer: correct,
      options: options,
    );
  }
}
