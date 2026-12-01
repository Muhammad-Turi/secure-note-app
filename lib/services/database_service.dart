import 'package:hive_flutter/hive_flutter.dart';

import '../models/note_model.dart';
import '../utils/constants.dart';
import 'encryption_service.dart';

class DatabaseService {
  late Box<NoteModel> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteModelAdapter());

    final key = await EncryptionService.getEncryptionKey();
    _box = await Hive.openBox<NoteModel>(
      AppConstants.notesBoxName,
      encryptionCipher: HiveAesCipher(key),
    );
  }

  Future<void> addNote(NoteModel note) => _box.put(note.id, note);

  List<NoteModel> getAllNotes() {
    final notes = _box.values.toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<void> updateNote(NoteModel note) => _box.put(note.id, note);

  Future<void> deleteNote(String id) => _box.delete(id);
}
