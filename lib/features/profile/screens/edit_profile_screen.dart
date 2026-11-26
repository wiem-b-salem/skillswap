import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/profile_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _skillsCtrl;
  late String _role;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.displayName ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
    _skillsCtrl = TextEditingController(
      text: (user?.skills ?? const []).join(', '),
    );
    _role = user?.role ?? UserRole.both;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      final skills = _skillsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      await ProfileRepository().update(
        uid: user.uid,
        displayName: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        role: _role,
        skills: skills,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('Profil mis à jour'))));
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Une erreur est survenue. Réessaie.')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Widget _roleChip(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _role == value,
      onSelected: (_) => setState(() => _role = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Modifier le profil'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _nameCtrl,
                  label: context.tr('Nom complet'),
                  prefixIcon: Icons.person_outline,
                  validator: Validators.required,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _bioCtrl,
                  label: context.tr('Bio'),
                  maxLines: 3,
                  maxLength: 200,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _skillsCtrl,
                  label: context.tr('Compétences (séparées par des virgules)'),
                  prefixIcon: Icons.psychology_outlined,
                ),
                const SizedBox(height: 20),
                Text(
                  context.tr('Je veux être'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _roleChip(UserRole.student, context.tr('Élève')),
                    _roleChip(UserRole.tutor, context.tr('Tuteur')),
                    _roleChip(UserRole.both, context.tr('Les deux')),
                  ],
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: context.tr('Enregistrer'),
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
