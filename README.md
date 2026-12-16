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
| Langues FR/EN/AR et RTL, thème conservé | Mariem | Terminée |
| Profil et Paramètres | Mariem | Terminée |
| NotificationService | Mariem | Terminée |
| Quiz du jour et publicités | Mariem | Terminée |
| Bonus : assistant IA Gemini | Mariem | Terminée |
| Offres, Accueil, Explorer, avis, profil du tuteur | Eya, repris par Mariem | Terminée |
| Bonus : mode hors ligne (Hive) | Eya, repris par Mariem | Terminée |
| Réservation et paiement en crédits | Wiem | Terminée |
| Confirmation, séances, portefeuille, notifications, recharge simulée | Wiem, repris par Mariem | Terminée |
| Bonus : recharge Stripe en mode test | Wiem | Recharge simulée en secours |

## Technologies

Flutter, Firebase (Authentication, Cloud Firestore, Messaging), Provider pour l'état, architecture « feature-first » avec le pattern repository.

Principaux packages : `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `google_sign_in`, `provider`, `intl`, `shared_preferences`, `http`, `flutter_local_notifications`, `lottie`, `google_fonts`, `google_mobile_ads`, `flutter_rating_bar`, `hive`, `hive_flutter`.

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
├─ main.dart                 initialisation de Firebase, du cache et des notifications
├─ app.dart                  MaterialApp, thèmes, providers, routes
├─ core/
│  ├─ cache/                 copie locale Hive et état de la connexion
│  ├─ l10n/                  traductions FR, EN, AR
│  ├─ models/                modèles Firestore et constantes
│  ├─ navigation/            onglets, menu latéral, routeur central
│  ├─ routes/app_routes.dart noms de routes
│  ├─ theme/                 couleurs et thèmes (Poppins, Cairo en arabe)
│  ├─ utils/                 validateurs, dates
│  └─ widgets/               composants partagés
└─ features/
   ├─ auth, splash, onboarding, profile, settings
   ├─ offers, explore, reviews
   ├─ bookings, wallet, notifications
   └─ quiz, ads, ai_assistant
```

Chaque fonctionnalité suit le même chemin : écran, provider, repository, puis Firebase ou API.

## Base de données Firestore

Collections : `users` (id = uid Firebase), `offers`, `bookings`, `reviews`, `transactions`.
Les modèles Dart sont dans `lib/core/models/` : `UserModel`, `OfferModel`, `BookingModel`, `ReviewModel`, `TransactionModel`, avec `fromMap(map, id)` et `toMap()`. Les valeurs fixes (rôles, statuts, types de transaction) sont dans `model_constants.dart` : ne jamais écrire `'pending'` à la main, utiliser `BookingStatus.pending`.

Règle des crédits : 10 crédits de bienvenue à l'inscription ; le prix est débité de l'élève à la réservation ; remboursement si refus ou annulation ; le tuteur est crédité quand la séance est marquée terminée. Chaque mouvement crée une `transaction`.

## Routes

Les noms de routes sont dans `AppRoutes` (`lib/core/routes/app_routes.dart`), avec l'argument attendu en commentaire. Exemple : `Navigator.pushNamed(context, AppRoutes.offerDetail, arguments: offerId);`.
Les routes `onboarding`, `home`, `login` et `register` sont dans `app.dart`, les autres dans `core/navigation/app_router.dart`.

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

## Navigation

Après la connexion, `AuthGate` affiche `MainShell` : une barre du bas à 4 onglets (Accueil, Explorer, Mes séances, Profil), **une pile de navigation par onglet**, et un menu latéral (Drawer).

- Écrans des onglets : `core/navigation/tab_roots.dart`.
- Autres écrans et leurs arguments : `core/navigation/app_router.dart`.
- Ouvrir un écran : `Navigator.of(context).pushNamed(AppRoutes.offerDetail, arguments: offer.id);`

Depuis un onglet, la page s'ouvre dans la pile de l'onglet. Depuis le menu latéral ou une notification, elle s'ouvre en plein écran.

## Réservations et crédits

Statuts : en attente, puis acceptée, refusée ou annulée ; une séance acceptée peut être terminée ou annulée (`booking_state_machine.dart`).

Chaque changement de statut et son mouvement de crédits sont faits dans **une seule transaction Firestore**, qui relit d'abord le statut : un double appui ne peut pas rembourser ou payer deux fois.

La recharge du portefeuille est **simulée** : aucun argent réel n'est débité.

## Avis

Un seul avis par séance terminée. L'avis, la séance et les notes moyennes du tuteur et de l'offre sont mis à jour dans la même transaction.

## Mode hors ligne

`LocalCache` (`lib/core/cache/`) garde une copie Hive des listes d'offres et de séances. Sans connexion, elles restent consultables et un bandeau l'indique. Réserver, payer ou changer un statut demande une connexion.

## Traductions FR/EN/AR et affichage RTL

- Le texte s'écrit **en français dans le code**, avec `context.tr('Texte')` (import : `core/l10n/app_localizations.dart`). Avec des variables : `context.tr('Bonjour {name}', {'name': nom})`.
- La traduction se met dans **son propre fichier** : `strings_common.dart` (Mariem), `strings_eya.dart` (Eya), `strings_wiem.dart` (Wiem), au format `'Texte en français': ['English', 'العربية'],`.
- Un texte sans traduction s'affiche en français : rien ne plante.
- L'arabe passe automatiquement de droite à gauche. Pour que vos écrans s'adaptent : utiliser `EdgeInsetsDirectional`, `AlignmentDirectional` et `TextAlign.start`/`end`, éviter `left` et `right`.
- Les messages de validation des formulaires sont traduits automatiquement par `AppTextField`.

## Langue et thème

`SettingsProvider` (`lib/features/settings/providers/`) garde la langue (fr, en, ar) et le thème (système, clair, sombre). Ils sont mémorisés avec `shared_preferences` et choisis dans l'écran Paramètres.


## Notifications

- `NotificationService` : autorisation, affichage, programmation et ouverture de l'écran au clic.
- `BookingNotifier` : écoute les séances tant que l'application est ouverte. Il prévient le tuteur d'une demande ou d'une annulation, et l'élève d'une acceptation, d'un refus, d'une annulation ou de la fin d'une séance. Un changement survenu application fermée est signalé à l'ouverture suivante.
- Rappel programmé une heure avant chaque séance acceptée ; il s'affiche aussi application fermée.

Firebase Messaging est intégré (jeton enregistré dans `users/{uid}.fcmToken`, réception gérée) ; l'envoi depuis la console Firebase n'a pas encore été validé.

Limite : prévenir un autre téléphone quand l'application y est fermée demande un serveur, non prévu dans ce projet.

Test : Menu, Paramètres, section « Notifications ».

## Quiz du jour

`QuizScreen` (`lib/features/quiz/`) charge 5 questions d'informatique depuis l'API REST **Open Trivia DB** (`http`), avec `FutureBuilder`, `ListView.builder`, un état de chargement et un écran d'erreur avec « Réessayer ». Les questions sont en anglais. L'API gratuite limite à environ une requête toutes les 5 secondes.

## Publicités (identifiants de test Google)

- **Bannière** : `AdBanner` (`lib/features/ads/widgets/ad_banner.dart`), affichée sur l'onglet Accueil par `MainShell`. Elle reste invisible tant qu'elle n'est pas chargée.
- **Interstitielle** : `InterstitialAdService.instance.show()` (`lib/features/ads/services/interstitial_ad_service.dart`). Elle est affichée à la fin du quiz et après la confirmation d'une réservation.
- Les identifiants sont ceux de **test** fournis par Google : aucune vraie publicité n'est diffusée. À remplacer par de vrais identifiants AdMob avant toute publication.

## Savoir qui est connecté

```dart
import 'package:provider/provider.dart';
import '<chemin>/features/auth/providers/auth_provider.dart';

final user = context.watch<AuthProvider>().user; // UserModel? (null si non connecté)
final uid = context.read<AuthProvider>().user!.uid;
```

L'écran de départ est choisi par `AuthGate` : chargement, Connexion si personne n'est connecté, sinon l'accueil.

## Ajouter son provider

Dans `lib/app.dart`, ajouter une ligne dans la liste `providers` du `MultiProvider`, par exemple `ChangeNotifierProvider(create: (_) => BookingProvider())`. Ce fichier est partagé : en cas de conflit, garder les deux lignes.

## Points à connaître

- Les règles de sécurité Firestore sont dans `firestore.rules`, à publier dans la console Firebase (Firestore Database, Règles).
- Sans serveur, c'est le téléphone d'une utilisatrice qui rembourse ou paie l'autre : les règles laissent donc un compte connecté modifier les crédits d'un autre. Acceptable pour un projet scolaire, pas pour une vraie application.
- Les publicités utilisent les identifiants de test de Google.
- Les clés secrètes ne doivent jamais être poussées sur GitHub.

## Tests

`flutter analyze`, puis `flutter test` : machine d'états, crédits, filtres, notifications, notes moyennes et cache.

## Assistant IA (Gemini)

`AiAssistantScreen` (`lib/features/ai_assistant/`) : l'étudiante décrit son problème, l'application envoie la description et la liste des offres actives à l'API Gemini (REST, package `http`), qui répond dans la langue de l'application et suggère des offres. Les identifiants d'offres renvoyés sont vérifiés par rapport aux vraies offres.

**La clé API n'est jamais dans le dépôt.** Pour lancer l'application avec l'assistant :

1. Créer une clé gratuite sur aistudio.google.com/apikey.
2. Créer un fichier `secrets.json` à la racine (ignoré par Git) : `{ "GEMINI_API_KEY": "votre_clé" }`.
3. Lancer : `flutter run -d <appareil> --dart-define-from-file=secrets.json`.

Sans clé, l'écran affiche un message clair (aucun plantage). La clé est embarquée dans l'application compilée : acceptable pour un projet scolaire, à remplacer par un appel via un serveur pour une vraie publication.
