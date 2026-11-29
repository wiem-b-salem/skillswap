import 'dart:convert';

import 'package:http/http.dart' as http;

import 'quiz_question.dart';

class QuizException implements Exception {
  const QuizException();
}

class QuizRepository {
  static const _url =
      'https://opentdb.com/api.php?amount=5&category=18&type=multiple&encode=url3986';

  Future<List<QuizQuestion>> fetchQuestions() async {
    final response = await http
        .get(Uri.parse(_url))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw const QuizException();

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['response_code'] != 0) throw const QuizException();

    final results = data['results'] as List;
    return results
        .map((item) => QuizQuestion.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
