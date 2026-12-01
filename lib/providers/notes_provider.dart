import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/note_model.dart';
import '../services/database_service.dart';
import '../services/file_service.dart';

class NotesProvider extends ChangeNotifier {
  final DatabaseService _db;
  NotesProvider(this._db);

  List<NoteModel> _notes = [];
  String _query = '';
  String _category = 'All';

  String get category => _category;
  bool get hasAnyNotes => _notes.isNotEmpty;

  List<NoteModel> get notes {
    final q = _query.toLowerCase();
    return _notes.where((n) {
      final matchesCategory = _category == 'All' || n.category == _category;
      final matchesQuery =
          q.isEmpty ||
          n.title.toLowerCase().contains(q) ||
          n.body.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void setQuery(String value) {
    _query = value.trim();
    notifyListeners();
  }

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void loadNotes() {
    _notes = _db.getAllNotes();
    notifyListeners();
  }

  Future<void> addNote({
    required String title,
    required String body,
    required String category,
    String? attachmentPath,
  }) async {
    final now = DateTime.now();
    final note = NoteModel(
      id: const Uuid().v4(),
      title: title,
      body: body,
      category: category,
      attachmentPath: attachmentPath,
      createdAt: now,
      updatedAt: now,
    );
    await _db.addNote(note);
    loadNotes();
  }

  Future<void> updateNote(NoteModel note) async {
    await _db.updateNote(note.copyWith());
    loadNotes();
  }

  Future<void> deleteNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      await FileService.delete(_notes[index].attachmentPath);
    }
    await _db.deleteNote(id);
    loadNotes();
  }
}
