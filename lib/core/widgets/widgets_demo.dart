import 'package:flutter/material.dart';

import 'widgets.dart';

class WidgetsDemoPage extends StatelessWidget {
  const WidgetsDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Composants')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AppTextField(label: 'Email', prefixIcon: Icons.mail_outline),
          const SizedBox(height: 12),
          const AppTextField(label: 'Mot de passe', isPassword: true),
          const SizedBox(height: 16),
          AppButton(label: 'Se connecter', onPressed: () {}),
          const SizedBox(height: 12),
          AppButton(
            label: 'Continuer avec Google',
            outlined: true,
            icon: Icons.login,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          const AppButton(label: 'Chargement', isLoading: true),
          const SizedBox(height: 16),
          const AppCard(child: Text('Une carte')),
          const SizedBox(
            height: 260,
            child: EmptyState(
              icon: Icons.search_off,
              title: 'Aucun résultat',
              message: 'Essaie un autre filtre.',
            ),
          ),
          SizedBox(
            height: 200,
            child: ErrorView(
              message: 'Une erreur est survenue',
              retryLabel: 'Réessayer',
              onRetry: () {},
            ),
          ),
        ],
      ),
    );
  }
}
