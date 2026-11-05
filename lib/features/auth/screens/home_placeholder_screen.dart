import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/widgets.dart';
import '../providers/auth_provider.dart';

class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('SkillSwap')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: user == null
            ? const LoadingIndicator()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour ${user.displayName} !',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email : ${user.email}'),
                        const SizedBox(height: 6),
                        Text('Rôle : ${user.role}'),
                        const SizedBox(height: 6),
                        Text('Crédits : ${user.credits}'),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AppButton(
                    label: 'Se déconnecter',
                    outlined: true,
                    onPressed: () => auth.signOut(),
                  ),
                ],
              ),
      ),
    );
  }
}
