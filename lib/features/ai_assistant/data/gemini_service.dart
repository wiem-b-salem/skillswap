import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const String kGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

class GeminiException implements Exception {
  final String code;

  const GeminiException(this.code);

  @override
  String toString() => 'GeminiException($code)';
}

class GeminiService {
  static const _models = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.6-flash',
  ];

  Future<String> generate({
    required String system,
    required String prompt,
  }) async {
    if (kGeminiApiKey.isEmpty) throw const GeminiException('no_key');

    var lastError = const GeminiException('model');

    for (final model in _models) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
      );

      final http.Response response;
      try {
        response = await http
            .post(
              uri,
              headers: {
                'x-goog-api-key': kGeminiApiKey,
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'system_instruction': {
                  'parts': [
                    {'text': system},
                  ],
                },
                'contents': [
                  {
                    'role': 'user',
                    'parts': [
                      {'text': prompt},
                    ],
                  },
                ],
                'generationConfig': {'responseMimeType': 'application/json'},
              }),
            )
            .timeout(const Duration(seconds: 30));
      } on TimeoutException {
        debugPrint('GEMINI $model : délai dépassé');
        lastError = const GeminiException('timeout');
        continue;
      } on http.ClientException catch (e) {
        debugPrint('GEMINI réseau : $e');
        throw const GeminiException('network');
      }

      final status = response.statusCode;
      if (status != 200) {
        debugPrint('GEMINI $model $status : ${response.body}');
        lastError = GeminiException('http_$status');
        if (status == 404 || status == 429 || status >= 500) continue;
        throw lastError;
      }

      try {
        final data =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final parts = data['candidates'][0]['content']['parts'] as List;
        final text = parts
            .where((p) => p['thought'] != true)
            .map((p) => p['text'] ?? '')
            .join();
        if (text.trim().isNotEmpty) return text;
      } catch (e) {
        debugPrint('GEMINI $model réponse illisible : $e');
      }
      lastError = const GeminiException('empty');
    }

    throw lastError;
  }
}
