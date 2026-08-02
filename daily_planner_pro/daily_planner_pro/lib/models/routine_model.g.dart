part of 'routine_model.dart';

class RoutineStepAdapter extends TypeAdapter<RoutineStep> {
  @override
  final int typeId = 6;

  @override
  RoutineStep read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoutineStep(
      title: fields[0] as String,
      time: fields[1] as String?,
      isDone: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, RoutineStep obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.time)
      ..writeByte(2)
      ..write(obj.isDone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoutineStepAdapter && runtimeType == other.runtimeType;
}

class RoutineScopeAdapter extends TypeAdapter<RoutineScope> {
  @override
  final int typeId = 7;

  @override
  RoutineScope read(BinaryReader reader) => RoutineScope.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, RoutineScope obj) => writer.writeByte(obj.index);

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoutineScopeAdapter && runtimeType == other.runtimeType;
}

class RoutineModelAdapter extends TypeAdapter<RoutineModel> {
  @override
  final int typeId = 8;

  @override
  RoutineModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoutineModel(
      id: fields[0] as String,
      title: fields[1] as String,
      scope: fields[2] as RoutineScope,
      steps: (fields[3] as List).cast<RoutineStep>(),
    );
  }

  @override
  void write(BinaryWriter writer, RoutineModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.scope)
      ..writeByte(3)
      ..write(obj.steps);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoutineModelAdapter && runtimeType == other.runtimeType;
}
