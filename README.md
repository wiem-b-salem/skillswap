# SkillSwap

Application mobile Flutter d'entraide entre étudiants : on propose des séances d'aide dans ce qu'on maîtrise et on réserve celles des autres avec des crédits.

Projet d'équipe de 3 : **Mariem**, **Eya**, **Wiem**. Durée : 4 semaines (3 novembre au 1er décembre 2026).

## Où en est le projet

| Tâche | Responsable | État |
|---|---|---|
| Setup : Flutter, GitHub, Firebase, dossiers, modèles, routes | Mariem | Terminée |
| Thème clair/sombre et composants partagés | Mariem | Terminée |
| Authentification : email, Google, crédits de bienvenue | Mariem | Terminée |
| Splash (Lottie) et Onboarding | Mariem | Terminée |
| Navigation (BottomNavigationBar, Drawer) | Mariem | Terminée |
| | Langues FR/EN/AR et RTL, thème conservé | Mariem | Terminée |
| Profil et Paramètres | Mariem | Terminée |
| NotificationService | Mariem | Terminée |
| Quiz du jour et publicités | Mariem | Terminée |
| Bonus : assistant IA Gemini | Mariem | Terminée |
| Catalogue, découverte, avis (offres, Explorer, profil tuteur, hors ligne) | Eya | À compléter |
| Réservation, crédits, séances, notifications, paiement | Wiem | À compléter |

## Technologies

Flutter, Firebase (Authentication, Cloud Firestore, Messaging), Provider pour l'état, architecture « feature-first » avec le pattern repository.

Principaux packages : `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `google_sign_in`, `provider`, `intl`, `shared_preferences`, `http`, `flutter_local_notifications`, `lottie`, `google_fonts`, `google_mobile_ads`, `flutter_rating_bar`.

> `google_fonts` est volontairement fixé en version 8.x : la version 9 est incompatible avec le thème actuel du projet.

## Installation sur un nouvel ordinateur

1. Cloner : `git clone https://github.com/wiem-b-salem/skillswap.git`, puis `cd skillswap`.
2. Aller sur la branche d'intégration : `git checkout develop`, puis créer sa branche : `git checkout -b <prénom>`.
3. Installer les packages : `flutter pub get`.
4. Ajouter son empreinte SHA-1 dans Firebase (pour Google Sign-In) : dans le dossier `android`, `gradlew signingReport`, copier la ligne `SHA1` de `Variant: debug`, puis dans la console Firebase : Paramètres du projet, application `skillswap (android)`, Ajouter une empreinte. Prévenir Mariem, qui régénère `google-services.json`.
5. Brancher un téléphone Android avec le débogage USB activé et lancer `flutter run`.

Android uniquement : Firebase n'est configuré que pour Android.

## Organisation Git

- `main` : version finale complète. **Personne n'y travaille.**
- `develop` : intégration du travail de l'équipe.
- `mariem`, `eya`, `wiem` : une branche par personne. On travaille uniquement sur sa branche.
- Chaque vendredi (et à chaque livrable utile aux autres) : Pull Request de sa branche vers `develop`, relue puis fusionnée.
- Après une fusion, chacune met sa branche à jour : `git checkout develop`, `git pull`, `git checkout <sa-branche>`, `git merge develop`, puis `flutter pub get`.
- Messages de commit : `feat:`, `fix:`, `chore:`, `docs:`.
- Ne jamais pousser directement sur `main` ou `develop`.

## Architecture et dossiers

```
lib/
├─ main.dart                 initialisation de Firebase
├─ app.dart                  MaterialApp, thèmes, providers, routes
├─ firebase_options.dart     généré par FlutterFire (Android)
├─ core/
│  ├─ routes/app_routes.dart       noms de routes de toute l'application
│  ├─ theme/                       AppColors, AppTheme (clair et sombre)
│  ├─ widgets/                     composants partagés (import : widgets.dart)
│  ├─ models/                      modèles Firestore et constantes
│  └─ utils/                       validateurs, dates Firestore
└─ features/
   ├─ auth/                        Mariem (data, providers, screens)
   ├─ offers, explore, reviews     Eya
   └─ bookings, wallet, notifications   Wiem
```

Chacune ne modifie que ses propres dossiers `features`. Les fichiers de `core/`, `app.dart` et `pubspec.yaml` sont gérés par Mariem : demander avant de les modifier.

## Base de données Firestore

Collections : `users` (id = uid Firebase), `offers`, `bookings`, `reviews`, `transactions`.
Les modèles Dart sont dans `lib/core/models/` : `UserModel`, `OfferModel`, `BookingModel`, `ReviewModel`, `TransactionModel`, avec `fromMap(map, id)` et `toMap()`. Les valeurs fixes (rôles, statuts, types de transaction) sont dans `model_constants.dart` : ne jamais écrire `'pending'` à la main, utiliser `BookingStatus.pending`.

Règle des crédits : 10 crédits de bienvenue à l'inscription ; le prix est débité de l'élève à la réservation ; remboursement si refus ou annulation ; le tuteur est crédité quand la séance est marquée terminée. Chaque mouvement crée une `transaction`.

## Routes

Les noms de routes sont dans `AppRoutes` (`lib/core/routes/app_routes.dart`), avec l'argument attendu en commentaire. Exemple : `Navigator.pushNamed(context, AppRoutes.offerDetail, arguments: offerId);`.
Les routes `login` et `register` sont déjà branchées dans `app.dart`. Les autres routes sont à ajouter par la personne qui crée l'écran.

## Utiliser le thème et les composants

Import unique : `import '../../../core/widgets/widgets.dart';` (adapter le nombre de `../`).
Composants : `AppButton` (plein, `outlined`, `isLoading`, `icon`), `AppTextField` (`isPassword`, `validator`), `AppCard`, `LoadingIndicator`, `EmptyState`, `ErrorView`.
Couleurs : `AppColors` ; thème : `AppTheme`. Ne pas écrire de couleurs en dur dans les écrans.
Les validateurs de formulaire sont dans `Validators` (`lib/core/utils/validators.dart`).

## Démarrage de l'application

1. `SplashScreen` : animation Lottie (`assets/lottie/splash.json`) pendant environ 2,4 secondes.
2. Première ouverture : `OnboardingScreen` (3 pages : Apprends, Partage, Gagne). Un indicateur est mémorisé dans `shared_preferences` (clé `onboarding_done`), l'Onboarding n'est donc plus affiché ensuite.
3. Ensuite : `AuthGate` (route `AppRoutes.home`), qui affiche la Connexion si personne n'est connecté, sinon l'accueil.

Pour revoir l'Onboarding pendant les tests : effacer les données de l'application dans les réglages Android.

## Animations Lottie

Les animations sont dans `assets/lottie/` (dossier déjà déclaré dans `pubspec.yaml`). Pour en ajouter une (par exemple celle de l'écran de confirmation), déposer le fichier `.json` dans ce dossier et l'utiliser avec `Lottie.asset('assets/lottie/<nom>.json', repeat: false)`. Après avoir récupéré la dernière version de `develop`, lancer `flutter pub get`.

## Navigation : comment brancher son écran

Après la connexion, `AuthGate` affiche `MainShell` (`lib/core/navigation/main_shell.dart`) : une barre du bas à 4 onglets (Accueil, Explorer, Mes séances, Profil), **une pile de navigation par onglet**, et un menu latéral (Drawer).

**1. Écran qui s'ouvre depuis un autre écran** (profil du tuteur, détail d'une offre, réservation, paiement...) : ouvrir `lib/core/navigation/app_router.dart` et remplacer le `PlaceholderScreen` de **votre** route par votre écran. L'argument de la route est dans la variable `args`.

**2. Écran racine d'un onglet** : ouvrir `lib/core/navigation/tab_roots.dart` et remplacer l'écran provisoire de votre onglet (Eya : `home()` et `explore()` ; Wiem : `sessions()`).

**3. Menu latéral** : dans l'`AppBar` d'un écran d'onglet, ajouter `leading: const AppMenuButton()`.

**4. Ouvrir un écran** :

```dart
Navigator.of(context).pushNamed(AppRoutes.offerDetail, arguments: offer.id);
```

Depuis un onglet, la page s'ouvre dans la pile de l'onglet (la barre du bas reste visible). Les pages ouvertes depuis le menu latéral s'ouvrent en plein écran.

Ne modifier que les lignes qui portent son prénom dans ces deux fichiers, pour éviter les conflits. Les noms de routes sont dans `AppRoutes`.

## Traductions FR/EN/AR et affichage RTL

- Le texte s'écrit **en français dans le code**, avec `context.tr('Texte')` (import : `core/l10n/app_localizations.dart`). Avec des variables : `context.tr('Bonjour {name}', {'name': nom})`.
- La traduction se met dans **son propre fichier** : `strings_common.dart` (Mariem), `strings_eya.dart` (Eya), `strings_wiem.dart` (Wiem), au format `'Texte en français': ['English', 'العربية'],`.
- Un texte sans traduction s'affiche en français : rien ne plante.
- L'arabe passe automatiquement de droite à gauche. Pour que vos écrans s'adaptent : utiliser `EdgeInsetsDirectional`, `AlignmentDirectional` et `TextAlign.start`/`end`, éviter `left` et `right`.
- Les messages de validation des formulaires sont traduits automatiquement par `AppTextField`.

## Langue et thème

`SettingsProvider` (`lib/features/settings/providers/`) garde la langue (fr, en, ar) et le thème (système, clair, sombre). Ils sont mémorisés avec `shared_preferences` et choisis dans l'écran Paramètres.


## Notifications

Le service est dans `lib/features/notifications/services/notification_service.dart` (accès : `NotificationService.instance`). Il est initialisé dans `main.dart`, et il demande l'autorisation, récupère le jeton Firebase Messaging et l'enregistre dans `users/{uid}.fcmToken` quand l'utilisatrice arrive dans l'application.

**Afficher une notification tout de suite** (par exemple : demande de séance reçue, séance acceptée ou refusée) :

```dart
await NotificationService.instance.show(
  id: booking.id.hashCode,
  title: 'Nouvelle demande',
  body: 'Une étudiante souhaite réserver une séance.',
  route: AppRoutes.sessionDetail, // écran ouvert au clic
  argument: booking.id,           // argument de la route
);
```

**Programmer un rappel** (par exemple 1 heure avant la séance) :

```dart
await NotificationService.instance.schedule(
  id: ('rappel_' + booking.id).hashCode,
  title: 'Rappel',
  body: 'Ta séance commence dans une heure.',
  when: booking.date.subtract(const Duration(hours: 1)),
  route: AppRoutes.sessionDetail,
  argument: booking.id,
);
await NotificationService.instance.cancel(('rappel_' + booking.id).hashCode); // annuler
```

**Déclencher la notification d'un tuteur** : écouter dans Firestore les réservations `bookings` où `tutorId` est l'utilisatrice et le statut est `pending`, et appeler `show` pour chaque nouveau document (`docChanges` de type `added`) tant que l'application est ouverte.

Un clic sur la notification ouvre la route indiquée, application ouverte, en arrière-plan ou fermée.Firebase Messaging est intégré (jeton enregistré dans `users/{uid}.fcmToken`, réception et affichage gérés dans le code) ; l'envoi d'un message depuis la console Firebase n'a pas encore été validé.

Limite : une notification envoyée d'un téléphone à un autre quand l'application est fermée demande un serveur (Cloud Functions), non disponible avec le plan gratuit. Les notifications sont locales (déclenchées par une action ou programmées).

Bouton de test : Menu, Paramètres, section « Notifications ».

## Quiz du jour

`QuizScreen` (`lib/features/quiz/`) charge 5 questions d'informatique depuis l'API REST **Open Trivia DB** (`http`), avec `FutureBuilder`, `ListView.builder`, un état de chargement et un écran d'erreur avec « Réessayer ». Les questions sont en anglais. L'API gratuite limite à environ une requête toutes les 5 secondes.

## Publicités (identifiants de test Google)

- **Bannière** : `AdBanner` (`lib/features/ads/widgets/ad_banner.dart`), affichée sur l'onglet Accueil par `MainShell`. Elle reste invisible tant qu'elle n'est pas chargée.
- **Interstitielle** : `InterstitialAdService.instance.show()` (`lib/features/ads/services/interstitial_ad_service.dart`). Elle est déjà appelée à la fin du quiz. **Wiem** : appeler `InterstitialAdService.instance.show();` quand l'écran de confirmation de réservation s'affiche.
- Les identifiants sont ceux de **test** fournis par Google : aucune vraie publicité n'est diffusée. À remplacer par de vrais identifiants AdMob avant toute publication.

## Savoir qui est connecté

```dart
import 'package:provider/provider.dart';
import '<chemin>/features/auth/providers/auth_provider.dart';

final user = context.watch<AuthProvider>().user; // UserModel? (null si non connecté)
final uid = context.read<AuthProvider>().user!.uid;
```

L'écran de départ est choisi par `AuthGate` : chargement, Connexion si personne n'est connecté, sinon l'accueil. L'accueil actuel (`HomePlaceholderScreen`) est **provisoire** : il sera remplacé par la navigation (tâche 5).

## Ajouter son provider

Dans `lib/app.dart`, ajouter une ligne dans la liste `providers` du `MultiProvider`, par exemple `ChangeNotifierProvider(create: (_) => BookingProvider())`. Ce fichier est partagé : en cas de conflit, garder les deux lignes.

## Points à connaître

- Les textes des écrans sont pour l'instant écrits en français dans le code : ils seront remplacés par des traductions FR/EN/AR (tâche 6).
- Firestore est en « mode test » (règles ouvertes) : elles expirent après 30 jours. Les vraies règles de sécurité seront ajoutées avant la fin du projet.
- Une identification AdMob **de test** est utilisée : aucune publicité réelle.
- Les clés secrètes (Gemini, Stripe) ne doivent jamais être poussées sur GitHub.

## Assistant IA (Gemini)

`AiAssistantScreen` (`lib/features/ai_assistant/`) : l'étudiante décrit son problème, l'application envoie la description et la liste des offres actives à l'API Gemini (REST, package `http`), qui répond dans la langue de l'application et suggère des offres. Les identifiants d'offres renvoyés sont vérifiés par rapport aux vraies offres.

**La clé API n'est jamais dans le dépôt.** Pour lancer l'application avec l'assistant :

1. Créer une clé gratuite sur aistudio.google.com/apikey.
2. Créer un fichier `secrets.json` à la racine (ignoré par Git) : `{ "GEMINI_API_KEY": "votre_clé" }`.
3. Lancer : `flutter run -d <appareil> --dart-define-from-file=secrets.json`.

Sans clé, l'écran affiche un message clair (aucun plantage). La clé est embarquée dans l'application compilée : acceptable pour un projet scolaire, à remplacer par un appel via un serveur pour une vraie publication.