import 'package:shared_preferences/shared_preferences.dart';

class DuaFavoritesRepository {
  DuaFavoritesRepository(this._prefs);

  static const _key = 'dua_favorites_v1';

  final SharedPreferences _prefs;

  List<String> get ids {
    final raw = _prefs.getStringList(_key);
    return raw == null ? [] : List<String>.from(raw);
  }

  bool isFavorite(String itemId) => ids.contains(itemId);

  Future<void> toggle(String itemId) async {
    final current = ids;
    if (current.contains(itemId)) {
      current.remove(itemId);
    } else {
      current.insert(0, itemId);
    }
    await _prefs.setStringList(_key, current);
  }
}
