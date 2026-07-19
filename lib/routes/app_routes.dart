import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/info_screen.dart';
import '../screens/search_screen.dart';
import '../screens/favorites_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String details = '/details';
  static const String info = '/info';
  static const String search = '/search';
  static const String favorites = '/favorites';

  static Map<String, WidgetBuilder> get routes => {
    home: (_) => const HomeScreen(),
    info: (_) => const InfoScreen(),
    search: (_) => const SearchScreen(),
    favorites: (_) => const FavoritesScreen(),
  };
}
