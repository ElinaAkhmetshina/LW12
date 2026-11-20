import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_item.dart';

class StorageService {
  static const String darkModeKey = 'app_theme_dark_mode';
  static const String displayNameKey = 'user_display_name';
  static const String notesKey = 'notes_list';

  static const String defaultDisplayName = 'Guest User';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) async {
    await _prefs.setBool(darkModeKey, isDark);
  }

  String loadDisplayName() => _prefs.getString(displayNameKey) ?? defaultDisplayName;

  Future<void> saveDisplayName(String name) async {
    await _prefs.setString(displayNameKey, name);
  }

  Future<void> saveNotes(List<NoteItem> notes) async {
    final List<Map<String, dynamic>> jsonList = notes.map((note) => note.toJson()).toList();
    final String jsonString = jsonEncode(jsonList);
    await _prefs.setString(notesKey, jsonString);
  }

  List<NoteItem> loadNotes() {
    final String? jsonString = _prefs.getString(notesKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NoteItem.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}