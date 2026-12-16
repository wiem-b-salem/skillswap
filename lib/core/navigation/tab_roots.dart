import 'package:flutter/material.dart';

import '../../features/bookings/screens/my_sessions_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

abstract final class TabRoots {
  static Widget home() => const HomeScreen();

  static Widget explore() => const ExploreScreen();

  static Widget sessions() => const MySessionsScreen();

  static Widget profile() => const ProfileScreen();
}
