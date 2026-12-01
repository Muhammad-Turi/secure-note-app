import 'package:hive/hive.dart';

class NoteModel {
  final String id;
  final String title;
  final String body;
  final String category;
  final String? attachmentPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.attachmentPath,
    required this.createdAt,
    required this.updatedAt,
  });

  NoteModel copyWith({
    String? title,
    String? body,
    String? category,
    String? attachmentPath,
    bool removeAttachment = false,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      attachmentPath: removeAttachment
          ? null
          : (attachmentPath ?? this.attachmentPath),
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class NoteModelAdapter extends TypeAdapter<NoteModel> {
  @override
  final int typeId = 0;

  @override
  NoteModel read(BinaryReader reader) {
    return NoteModel(
      id: reader.readString(),
      title: reader.readString(),
      body: reader.readString(),
      category: reader.readString(),
      attachmentPath: reader.read() as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, NoteModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.body);
    writer.writeString(obj.category);
    writer.write(obj.attachmentPath);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
