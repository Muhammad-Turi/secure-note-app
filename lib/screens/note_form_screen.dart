import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_model.dart';
import '../providers/notes_provider.dart';
import '../services/file_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class NoteFormScreen extends StatefulWidget {
  final NoteModel? note;
  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final ValueNotifier<String> _category;
  late final ValueNotifier<String?> _attachment;
  String? _originalPath;

  bool get _isEdit => widget.note != null;
  bool _isImage(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.jpg') ||
        p.endsWith('.jpeg') ||
        p.endsWith('.png') ||
        p.endsWith('.webp');
  }

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.note?.body ?? '');
    _category = ValueNotifier(
      widget.note?.category ?? AppConstants.categories.first,
    );
    _attachment = ValueNotifier(widget.note?.attachmentPath);
    _originalPath = widget.note?.attachmentPath;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _category.dispose();
    _attachment.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attachments work on Android/iOS only')),
      );
      return;
    }
    final saved = await FileService.pickAndSave();
    if (saved == null) return;

    final current = _attachment.value;
    if (current != null && current != _originalPath) {
      await FileService.delete(current);
    }
    _attachment.value = saved;
  }

  Future<void> _removeFile() async {
    final current = _attachment.value;
    if (current != null && current != _originalPath) {
      await FileService.delete(current);
    }
    _attachment.value = null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<NotesProvider>();
    final attachment = _attachment.value;

    if (_isEdit) {
      await provider.updateNote(
        widget.note!.copyWith(
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
          category: _category.value,
          attachmentPath: attachment,
          removeAttachment: attachment == null,
        ),
      );
      if (_originalPath != null && _originalPath != attachment) {
        await FileService.delete(_originalPath);
      }
    } else {
      await provider.addNote(
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
        category: _category.value,
        attachmentPath: attachment,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEdit ? 'Note updated' : 'Note saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Note' : 'New Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save',
            onPressed: _save,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.title,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  ValueListenableBuilder<String>(
                    valueListenable: _category,
                    builder: (_, value, __) => DropdownButtonFormField<String>(
                      value: value,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => _category.value = v!,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _bodyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.body,
                    minLines: 6,
                    maxLines: 12,
                  ),
                  const SizedBox(height: 16),

                  ValueListenableBuilder<String?>(
                    valueListenable: _attachment,
                    builder: (_, path, __) => Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(Icons.attach_file),
                            label: Text(
                              path == null ? 'Attach file' : 'Replace file',
                            ),
                          ),
                        ),
                        if (path != null)
                          Card(
                            margin: const EdgeInsets.only(top: 8),
                            child: ListTile(
                              leading: _isImage(path)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(path),
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.broken_image),
                                      ),
                                    )
                                  : const Icon(Icons.insert_drive_file),

                              title: Text(
                                FileService.displayName(path),
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: const Text(
                                'Saved in app private storage',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.close),
                                tooltip: 'Remove',
                                onPressed: _removeFile,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: Text(_isEdit ? 'Update Note' : 'Save Note'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
