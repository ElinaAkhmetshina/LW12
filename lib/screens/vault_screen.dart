import 'package:flutter/material.dart';
import '../models/note_item.dart';
import '../services/storage_service.dart';

class VaultScreen extends StatefulWidget {
  final StorageService storage;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final String initialDisplayName;
  final List<NoteItem> initialNotes;

  const VaultScreen({
    super.key,
    required this.storage,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.initialDisplayName,
    required this.initialNotes,
  });

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late String _displayName;
  late List<NoteItem> _notes;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _displayName = widget.initialDisplayName;
    _notes = List.of(widget.initialNotes);
    if (_displayName != StorageService.defaultDisplayName) {
      _nameController.text = _displayName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    FocusScope.of(context).unfocus();

    if (name.isEmpty) {
      _showSnack('Please enter a username first.');
      return;
    }

    await widget.storage.saveDisplayName(name);
    if (!mounted) return;
    setState(() => _displayName = name);
    _showSnack('Username saved!');
  }

  Future<void> _persistNotes() => widget.storage.saveNotes(_notes);

  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    setState(() => _notes.insert(0, NoteItem.create(title)));
    _noteController.clear();
    await _persistNotes();
  }

  Future<void> _toggleNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;

    setState(() {
      _notes[index] = _notes[index].copyWith(isCompleted: !_notes[index].isCompleted);
    });
    await _persistNotes();
  }

  Future<void> _deleteNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final removed = _notes[index];
    setState(() => _notes.removeAt(index));
    await _persistNotes();
    if (!mounted) return;
    _showSnack('"${removed.title}" deleted');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(message),
      ));
  }

  // ───────────── UI ─────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes Vault'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 16),
                        _buildSettingsCard(),
                        const SizedBox(height: 16),
                        _buildAddNoteRow(),
                        const SizedBox(height: 20),
                        Text(
                          'My Notes (${_notes.length})',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_notes.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState())
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    sliver: SliverList.separated(
                      itemCount: _notes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _buildNoteTile(_notes[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final scheme = Theme.of(context).colorScheme;
    final completed = _notes.where((n) => n.isCompleted).length;
    final initial = _displayName.isNotEmpty ? _displayName[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: scheme.primary,
            child: Text(
              initial,
              style: TextStyle(color: scheme.onPrimary, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome back,', style: TextStyle(color: scheme.onPrimaryContainer)),
                Text(
                  _displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onPrimaryContainer,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed of ${_notes.length} notes completed',
                  style: TextStyle(color: scheme.onPrimaryContainer, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(widget.isDarkMode ? Icons.dark_mode : Icons.light_mode),
              title: const Text('Dark Mode'),
              subtitle: const Text('Saved automatically'),
              value: widget.isDarkMode,
              onChanged: widget.onThemeChanged,
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _saveName(),
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      hintText: 'Enter your name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _saveName,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddNoteRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _noteController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addNote(),
            decoration: const InputDecoration(
              labelText: 'New note',
              hintText: 'What do you need to remember?',
              prefixIcon: Icon(Icons.edit_note),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filled(
          tooltip: 'Add note',
          iconSize: 28,
          onPressed: _addNote,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _buildNoteTile(NoteItem note) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteNote(note.id),
      child: Card(
        margin: EdgeInsets.zero,
        child: CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          value: note.isCompleted,
          onChanged: (_) => _toggleNote(note.id),
          title: Text(
            note.title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              decoration: note.isCompleted ? TextDecoration.lineThrough : null,
              color: note.isCompleted ? scheme.outline : null,
            ),
          ),
          subtitle: Row(
            children: [
              Icon(Icons.schedule, size: 14, color: scheme.outline),
              const SizedBox(width: 4),
              Text(note.dateText, style: TextStyle(color: scheme.outline, fontSize: 12)),
            ],
          ),
          secondary: IconButton(
            tooltip: 'Delete note',
            icon: Icon(Icons.delete_outline, color: scheme.error),
            onPressed: () => _deleteNote(note.id),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_alt_outlined, size: 72, color: scheme.outline),
          const SizedBox(height: 12),
          const Text('No notes yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            'Add your first note above.\nIt will be saved on your device.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}