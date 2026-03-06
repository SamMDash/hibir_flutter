import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();
  static const _key = 'favorite_calculators';

  final ValueNotifier<Set<String>> favorites = ValueNotifier(<String>{});
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? <String>[];
    favorites.value = stored.toSet();
    _initialized = true;
  }

  Future<void> toggleFavorite(String id) async {
    await init();
    final current = Set<String>.from(favorites.value);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    favorites.value = current;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, current.toList());
  }

  Future<bool> isFavorite(String id) async {
    await init();
    return favorites.value.contains(id);
  }
}
