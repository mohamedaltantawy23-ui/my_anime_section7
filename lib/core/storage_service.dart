import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._internal();
  static final StorageService instance = StorageService._internal();

  static const String _usersKey = 'registered_users_map';
  static const String _currentUserKey = 'logged_in_user';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? get currentUser => _prefs.getString(_currentUserKey);
  bool get isLoggedIn => currentUser != null && currentUser!.isNotEmpty;

  Map<String, String> _getUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, v.toString()));
  }

  Future<String?> signUp(String username, String password) async {
    final users = _getUsers();
    if (users.containsKey(username)) {
      return 'Username already exists';
    }
    users[username] = password;
    await _prefs.setString(_usersKey, jsonEncode(users));
    return null;
  }

  Future<bool> logIn(String username, String password) async {
    final users = _getUsers();
    if (users[username] == password) {
      await _prefs.setString(_currentUserKey, username);
      return true;
    }
    return false;
  }

  Future<void> logOut() async {
    await _prefs.remove(_currentUserKey);
  }

  String _favKeyForCurrentUser() {
    final user = currentUser ?? 'guest';
    return 'favourites_$user';
  }

  List<String> getFavouriteIds() {
    return _prefs.getStringList(_favKeyForCurrentUser()) ?? [];
  }

  Future<void> toggleFavourite(String animeId) async {
    final ids = List<String>.from(getFavouriteIds());
    if (ids.contains(animeId)) {
      ids.remove(animeId);
    } else {
      ids.add(animeId);
    }
    await _prefs.setStringList(_favKeyForCurrentUser(), ids);
  }
}
