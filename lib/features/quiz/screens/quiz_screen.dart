import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../ads/services/interstitial_ad_service.dart';
import '../data/quiz_question.dart';
import '../data/quiz_repository.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _repository = QuizRepository();
  late Future<List<QuizQuestion>> _future;
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchQuestions();
  }

  void _reload() {
    setState(() {
      _future = _repository.fetchQuestions();
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
    });
  }

  void _answer(QuizQuestion question, String option) {
    if (_selected != null) return;
    setState(() {
      _selected = option;
      if (option == question.correctAnswer) _score++;
    });
  }

  void _next(int total) {
    if (_index + 1 >= total) {
      setState(() => _finished = true);
      InterstitialAdService.instance.show();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  Color? _answerColor(QuizQuestion question, String option) {
    if (_selected == null) return null;
    if (option == question.correctAnswer) {
      return AppColors.success.withValues(alpha: 0.18);
    }
    if (option == _selected) {
      return AppColors.error.withValues(alpha: 0.18);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Quiz du jour'))),
      body: FutureBuilder<List<QuizQuestion>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return ErrorView(
              message: context.tr(
                'Impossible de charger le quiz. Vérifie ta connexion.',
              ),
              retryLabel: context.tr('Réessayer'),
              onRetry: _reload,
            );
          }
          final questions = snapshot.data!;
          return _finished
              ? _buildResult(context, questions.length)
              : _buildQuestion(context, questions);
        },
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, List<QuizQuestion> questions) {
    final theme = Theme.of(context);
    final question = questions[_index];
    final total = questions.length;
    final isLast = _index + 1 >= total;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Question {n} sur {total}', {
              'n': '${_index + 1}',
              'total': '$total',
            }),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_index + 1) / total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 24),
          Text(
            question.question,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, i) {
                final option = question.options[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: _answerColor(question, option),
                    child: ListTile(
                      title: Text(option),
                      onTap: () => _answer(question, option),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_selected != null)
            AppButton(
              label: context.tr(isLast ? 'Terminer' : 'Suivant'),
              onPressed: () => _next(total),
            ),
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context, int total) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Score : {n} / {total}', {
                'n': '$_score',
                'total': '$total',
              }),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('Les questions sont en anglais.'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            AppButton(label: context.tr('Rejouer'), onPressed: _reload),
            const SizedBox(height: 12),
            AppButton(
              label: context.tr('Terminer'),
              outlined: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
