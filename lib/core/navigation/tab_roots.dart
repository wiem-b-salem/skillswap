import 'package:flutter/material.dart';

import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import 'placeholder_screen.dart';

abstract final class TabRoots {
  static Widget home() => const HomeScreen();

  static Widget explore() => const ExploreScreen();

  // Remplacé à l'étape 4.
  static Widget sessions() =>
      const PlaceholderScreen(title: 'Mes séances', showMenu: true);

  static Widget profile() => const ProfileScreen();
}
