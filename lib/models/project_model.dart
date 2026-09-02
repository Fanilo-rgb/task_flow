import 'package:hive/hive.dart';

/// typeId = 0. On écrit l'adapter Hive à la main (pas besoin de build_runner,
/// ça évite un point de friction en période de rush).
class Project extends HiveObject {
  String id;
  String title;
  bool isArchived;
  DateTime createdAt;
  DateTime updatedAt;

  Project({
    required this.id,
    required this.title,
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Project copyWith({String? title, bool? isArchived}) {
    return Project(
      id: id,
      title: title ?? this.title,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class ProjectAdapter extends TypeAdapter<Project> {
  @override
  final int typeId = 0;

  @override
  Project read(BinaryReader reader) {
    final map = reader.readMap();
    return Project(
      id: map['id'] as String,
      title: map['title'] as String,
      isArchived: map['isArchived'] as bool? ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  @override
  void write(BinaryWriter writer, Project obj) {
    writer.writeMap({
      'id': obj.id,
      'title': obj.title,
      'isArchived': obj.isArchived,
      'createdAt': obj.createdAt.toIso8601String(),
      'updatedAt': obj.updatedAt.toIso8601String(),
    });
  }
}
