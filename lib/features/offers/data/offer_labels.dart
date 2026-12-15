import '../../../core/models/model_constants.dart';

/// Textes affichés pour les valeurs fixes des offres.
/// À utiliser avec context.tr(...) pour la traduction.
abstract final class OfferLabels {
  static const categories = [
    'Programmation',
    'Mathématiques',
    'Physique',
    'Langues',
    'Design',
    'Gestion',
    'Musique',
    'Autre',
  ];

  static const levels = {
    OfferLevel.beginner: 'Débutant',
    OfferLevel.intermediate: 'Intermédiaire',
    OfferLevel.advanced: 'Avancé',
  };

  static const modes = {
    OfferMode.inPerson: 'En personne',
    OfferMode.meet: 'En ligne (Meet)',
    OfferMode.both: 'Les deux',
  };

  static const days = {
    'mon': 'Lun',
    'tue': 'Mar',
    'wed': 'Mer',
    'thu': 'Jeu',
    'fri': 'Ven',
    'sat': 'Sam',
    'sun': 'Dim',
  };
}
