import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class FileService {
  static Future<String?> pickAndSave() async {
    final result = await FilePicker.pickFiles();
    final path = (result == null || result.isEmpty) ? null : result.first.path;
    if (path == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'attachments'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final name = '${const Uuid().v4()}_${p.basename(path)}';
    final saved = await File(path).copy(p.join(folder.path, name));
    return saved.path;
  }

  static Future<void> delete(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  static String displayName(String path) {
    final name = p.basename(path);
    final i = name.indexOf('_');
    return i == -1 ? name : name.substring(i + 1);
  }
}
