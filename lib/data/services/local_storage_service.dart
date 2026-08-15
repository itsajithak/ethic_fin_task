import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _recentSearchesKey = 'recent_searches';
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  List<String> getRecentSearches() {
    return _prefs.getStringList(_recentSearchesKey) ?? [];
  }

  Future<List<String>> saveSearch(String username) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return getRecentSearches();

    final current = getRecentSearches().toList();
    // Remove if already exists (case-insensitive)
    current.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    
    // Add to the top of the list
    current.insert(0, trimmed);

    // Keep only the last 5 searches
    final updated = current.length > 5 ? current.sublist(0, 5) : current;

    await _prefs.setStringList(_recentSearchesKey, updated);
    return updated;
  }

  Future<List<String>> clearRecentSearches() async {
    await _prefs.remove(_recentSearchesKey);
    return [];
  }
}
