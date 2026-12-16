import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/offer_labels.dart';
import '../providers/offer_provider.dart';

/// Crée une offre, ou modifie [offer] si elle est fournie.
class CreateOfferScreen extends StatefulWidget {
  final OfferModel? offer;

  const CreateOfferScreen({super.key, this.offer});

  @override
  State<CreateOfferScreen> createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  static const _durations = [30, 60, 90, 120];

  final _formKey = GlobalKey<FormState>();
  late final String _id;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _locationCtrl;
  String? _category;
  int _duration = 60;
  String _level = OfferLevel.beginner;
  String _mode = OfferMode.both;
  Set<String> _days = {};
  bool _submitted = false;

  bool get _isNew => widget.offer == null;

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;
    _id = offer?.id ?? context.read<OfferProvider>().newId();
    _titleCtrl = TextEditingController(text: offer?.title ?? '');
    _descriptionCtrl = TextEditingController(text: offer?.description ?? '');
    _priceCtrl = TextEditingController(
      text: offer == null ? '' : '${offer.price}',
    );
    _locationCtrl = TextEditingController(text: offer?.location ?? '');
    if (offer != null) {
      _category = offer.category;
      _duration = offer.durationMin;
      _level = offer.level;
      _mode = offer.mode;
      _days = offer.availableDays.toSet();
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    if ((value ?? '').trim().length < 5) return '5 caractères minimum';
    return null;
  }

  String? _validateDescription(String? value) {
    if ((value ?? '').trim().length < 10) return '10 caractères minimum';
    return null;
  }

  String? _validatePrice(String? value) {
    final price = int.tryParse((value ?? '').trim());
    if (price == null || price < 1 || price > 50) {
      return 'Entre un nombre entre 1 et 50';
    }
    return null;
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final fieldsOk = _formKey.currentState!.validate();
    final user = context.read<AuthProvider>().user;
    if (!fieldsOk || _category == null || _days.isEmpty || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Vérifie les champs signalés en rouge.'),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final offer = OfferModel(
      id: _id,
      tutorId: user.uid,
      tutorName: user.displayName,
      title: _titleCtrl.text.trim(),
      category: _category!,
      description: _descriptionCtrl.text.trim(),
      price: int.parse(_priceCtrl.text.trim()),
      durationMin: _duration,
      level: _level,
      mode: _mode,
      location: _mode == OfferMode.meet ? '' : _locationCtrl.text.trim(),
      availableDays: WeekDays.all.where(_days.contains).toList(),
      createdAt: widget.offer?.createdAt ?? DateTime.now(),
    );

    final ok = await context.read<OfferProvider>().save(offer, isNew: _isNew);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            ok ? 'Offre enregistrée' : 'Une erreur est survenue. Réessaie.',
          ),
        ),
        backgroundColor: ok ? null : Theme.of(context).colorScheme.error,
      ),
    );
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<OfferProvider>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(_isNew ? 'Créer une offre' : "Modifier l'offre"),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _titleCtrl,
                  label: context.tr("Titre de l'offre"),
                  prefixIcon: Icons.title,
                  maxLength: 60,
                  textInputAction: TextInputAction.next,
                  validator: _validateTitle,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _descriptionCtrl,
                  label: context.tr('Description'),
                  maxLines: 4,
                  maxLength: 400,
                  validator: _validateDescription,
                ),
                _section('Catégorie'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final category in OfferLabels.categories)
                      ChoiceChip(
                        label: Text(context.tr(category)),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                  ],
                ),
                if (_submitted && _category == null)
                  _errorText('Choisis une catégorie'),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _priceCtrl,
                  label: context.tr('Prix en crédits'),
                  prefixIcon: Icons.toll_outlined,
                  keyboardType: TextInputType.number,
                  validator: _validatePrice,
                ),
                _section('Durée'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final duration in _durations)
                      ChoiceChip(
                        label: Text('$duration min'),
                        selected: _duration == duration,
                        onSelected: (_) => setState(() => _duration = duration),
                      ),
                  ],
                ),
                _section('Niveau'),
                _choices(
                  OfferLabels.levels,
                  _level,
                  (value) => setState(() => _level = value),
                ),
                _section('Format de la séance'),
                _choices(
                  OfferLabels.modes,
                  _mode,
                  (value) => setState(() => _mode = value),
                ),
                if (_mode != OfferMode.meet) ...[
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _locationCtrl,
                    label: context.tr('Lieu'),
                    prefixIcon: Icons.place_outlined,
                    validator: Validators.required,
                  ),
                ],
                _section('Jours disponibles'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final day in OfferLabels.days.entries)
                      FilterChip(
                        label: Text(context.tr(day.value)),
                        selected: _days.contains(day.key),
                        onSelected: (selected) => setState(() {
                          selected ? _days.add(day.key) : _days.remove(day.key);
                        }),
                      ),
                  ],
                ),
                if (_submitted && _days.isEmpty)
                  _errorText('Choisis au moins un jour'),
                const SizedBox(height: 28),
                AppButton(
                  label: context.tr(_isNew ? "Publier l'offre" : 'Enregistrer'),
                  isLoading: isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        context.tr(title),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }

  Widget _errorText(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        context.tr(message),
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _choices(
    Map<String, String> labels,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final entry in labels.entries)
          ChoiceChip(
            label: Text(context.tr(entry.value)),
            selected: selected == entry.key,
            onSelected: (_) => onSelected(entry.key),
          ),
      ],
    );
  }
}
