// GENERATED-STYLE ADAPTER — hand-written to match hive_generator output.
// If you run `flutter pub run build_runner build`, it will regenerate this
// file from the @HiveType/@HiveField annotations in task_model.dart.
part of 'task_model.dart';

class ChecklistItemAdapter extends TypeAdapter<ChecklistItem> {
  @override
  final int typeId = 3;

  @override
  ChecklistItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChecklistItem(
      title: fields[0] as String,
      isDone: fields[1] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ChecklistItem obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.isDone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChecklistItemAdapter && runtimeType == other.runtimeType;
}

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 4;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      categoryId: fields[3] as String,
      priority: fields[4] as TaskPriority,
      date: fields[5] as DateTime,
      startTime: fields[6] as DateTime?,
      endTime: fields[7] as DateTime?,
      repeat: fields[8] as RepeatType,
      reminderTime: fields[9] as DateTime?,
      notes: fields[10] as String,
      status: fields[11] as TaskStatus,
      isPinned: fields[12] as bool,
      isFavorite: fields[13] as bool,
      checklist: (fields[14] as List).cast<ChecklistItem>(),
      sortOrder: fields[15] as int,
      createdAt: fields[16] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.categoryId)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.startTime)
      ..writeByte(7)
      ..write(obj.endTime)
      ..writeByte(8)
      ..write(obj.repeat)
      ..writeByte(9)
      ..write(obj.reminderTime)
      ..writeByte(10)
      ..write(obj.notes)
      ..writeByte(11)
      ..write(obj.status)
      ..writeByte(12)
      ..write(obj.isPinned)
      ..writeByte(13)
      ..write(obj.isFavorite)
      ..writeByte(14)
      ..write(obj.checklist)
      ..writeByte(15)
      ..write(obj.sortOrder)
      ..writeByte(16)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter && runtimeType == other.runtimeType;
}

class TaskPriorityAdapter extends TypeAdapter<TaskPriority> {
  @override
  final int typeId = 0;

  @override
  TaskPriority read(BinaryReader reader) => TaskPriority.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, TaskPriority obj) => writer.writeByte(obj.index);

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskPriorityAdapter && runtimeType == other.runtimeType;
}

class TaskStatusAdapter extends TypeAdapter<TaskStatus> {
  @override
  final int typeId = 1;

  @override
  TaskStatus read(BinaryReader reader) => TaskStatus.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, TaskStatus obj) => writer.writeByte(obj.index);

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskStatusAdapter && runtimeType == other.runtimeType;
}

class RepeatTypeAdapter extends TypeAdapter<RepeatType> {
  @override
  final int typeId = 2;

  @override
  RepeatType read(BinaryReader reader) => RepeatType.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, RepeatType obj) => writer.writeByte(obj.index);

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepeatTypeAdapter && runtimeType == other.runtimeType;
}
