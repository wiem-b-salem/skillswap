import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/navigation/app_menu_button.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _roleLabel(BuildContext context, String role) {
    switch (role) {
      case UserRole.student:
        return context.tr('Élève');
      case UserRole.tutor:
        return context.tr('Tuteur');
      default:
        return context.tr('Élève et tuteur');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Profil')),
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
                      Text(
                        context.tr('Rôle : {role}', {
                          'role': _roleLabel(context, user.role),
                        }),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('Crédits : {n}', {'n': '${user.credits}'}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Bio'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user.bio.isEmpty
                            ? context.tr('Aucune bio pour le moment.')
                            : user.bio,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('Compétences'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      user.skills.isEmpty
                          ? Text(context.tr('Aucune compétence ajoutée.'))
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final skill in user.skills)
                                  Chip(label: Text(skill)),
                              ],
                            ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: context.tr('Modifier le profil'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.profileEdit),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.tr('Paramètres'),
                  outlined: true,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.settings),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.tr('Se déconnecter'),
                  outlined: true,
                  onPressed: () => auth.signOut(),
                ),
              ],
            ),
    );
  }
}
