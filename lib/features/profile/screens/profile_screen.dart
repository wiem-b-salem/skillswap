import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/model_constants.dart';
import '../../../core/navigation/app_menu_button.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _roleLabel(String role) {
    switch (role) {
      case UserRole.student:
        return 'Élève';
      case UserRole.tutor:
        return 'Tuteur';
      default:
        return 'Élève et tuteur';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        leading: const AppMenuButton(),
      ),
      body: user == null
          ? const LoadingIndicator()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      user.displayName.isEmpty
                          ? '?'
                          : user.displayName.substring(0, 1).toUpperCase(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.displayName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rôle : ${_roleLabel(user.role)}'),
                      const SizedBox(height: 6),
                      Text('Crédits : ${user.credits}'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Se déconnecter',
                  outlined: true,
                  onPressed: () => auth.signOut(),
                ),
              ],
            ),
    );
  }
}
