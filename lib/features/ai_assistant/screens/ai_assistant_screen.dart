import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../data/assistant_service.dart';
import '../data/gemini_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _service = AssistantService();
  bool _loading = false;
  AiSuggestion? _result;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _languageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية (arabe)';
      default:
        return 'français';
    }
  }

  String _errorText(Object error) {
    final code = error is GeminiException ? error.code : '';
    if (code == 'no_key') {
      return context.tr(
        "La clé Gemini est absente : lance l'application avec --dart-define-from-file=secrets.json.",
      );
    }
    if (code == 'http_429') {
      return context.tr('Trop de demandes : réessaie dans une minute.');
    }
    if (code == 'http_400' || code == 'http_401' || code == 'http_403') {
      return context.tr(
        'Clé Gemini invalide ou service indisponible dans ton pays.',
      );
    }
    return context.tr("L'assistant est indisponible pour le moment. Réessaie.");
  }

  Future<void> _ask() async {
    final problem = _controller.text.trim();
    if (problem.isEmpty || _loading) return;

    final language = _languageName(
      Localizations.localeOf(context).languageCode,
    );
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await _service.suggest(
        problem: problem,
        languageName: language,
      );
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e, st) {
      debugPrint('ERREUR ASSISTANT: $e');
      debugPrint('$st');
      if (!mounted) return;
      setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Assistant IA'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppTextField(
              controller: _controller,
              label: context.tr('Décris ton problème'),
              hint: context.tr(
                'Exemple : je ne comprends pas les listes en Flutter',
              ),
              maxLines: 4,
              prefixIcon: Icons.auto_awesome_outlined,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: context.tr("Demander à l'assistant"),
              isLoading: _loading,
              onPressed: _ask,
            ),
            if (_error != null) ...[
              const SizedBox(height: 20),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (result != null) ...[
              const SizedBox(height: 24),
              AppCard(child: Text(result.answer)),
              if (result.offers.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  context.tr('Offres suggérées'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                for (final offer in result.offers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.offerDetail, arguments: offer.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            offer.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr(
                              '{category} · {tutor} · {price} crédits',
                              {
                                'category': offer.category,
                                'tutor': offer.tutorName,
                                'price': '${offer.price}',
                              },
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    context.tr('Aucune offre ne correspond pour le moment.'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
