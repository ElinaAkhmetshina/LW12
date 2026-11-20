import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/note_item.dart';
import 'screens/vault_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  final isDarkMode = storage.loadDarkMode();
  final displayName = storage.loadDisplayName();
  final notes = storage.loadNotes();

  runApp(NotesVaultApp(
    storage: storage,
    initialDarkMode: isDarkMode,
    initialDisplayName: displayName,
    initialNotes: notes,
  ));
}

class NotesVaultApp extends StatefulWidget {
  final StorageService storage;
  final bool initialDarkMode;
  final String initialDisplayName;
  final List<NoteItem> initialNotes;

  const NotesVaultApp({
    super.key,
    required this.storage,
    required this.initialDarkMode,
    required this.initialDisplayName,
    required this.initialNotes,
  });

  @override
  State<NotesVaultApp> createState() => _NotesVaultAppState();
}

class _NotesVaultAppState extends State<NotesVaultApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  void _onThemeChanged(bool value) {
    setState(() => _isDarkMode = value);
    widget.storage.saveDarkMode(value);
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown, brightness: brightness),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes Vault',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: VaultScreen(
        storage: widget.storage,
        isDarkMode: _isDarkMode,
        onThemeChanged: _onThemeChanged,
        initialDisplayName: widget.initialDisplayName,
        initialNotes: widget.initialNotes,
      ),
    );
  }
}