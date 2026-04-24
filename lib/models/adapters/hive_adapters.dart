import 'package:hive/hive.dart';

import '../session_model.dart';
import '../settings_model.dart';

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(SessionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(SettingsModelAdapter());
  }
}

class SessionModelAdapter extends TypeAdapter<SessionModel> {
  @override
  final int typeId = 0;

  @override
  SessionModel read(BinaryReader reader) {
    final totalFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < totalFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SessionModel(
      id: fields[0] as String,
      startedAt: fields[1] as DateTime,
      plannedDurationSeconds: fields[2] as int,
      actualDurationSeconds: fields[3] as int,
      completed: fields[4] as bool,
      label: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SessionModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startedAt)
      ..writeByte(2)
      ..write(obj.plannedDurationSeconds)
      ..writeByte(3)
      ..write(obj.actualDurationSeconds)
      ..writeByte(4)
      ..write(obj.completed)
      ..writeByte(5)
      ..write(obj.label);
  }
}

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 1;

  @override
  SettingsModel read(BinaryReader reader) {
    final totalFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < totalFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SettingsModel(
      sessionDurationMinutes: fields[0] as int,
      sessionsPerVessel: fields[1] as int,
      strictMode: fields[2] as bool,
      soundEnabled: fields[3] as bool,
      vesselStyle: fields[4] as String,
      notificationsEnabled: fields[5] as bool,
      dailyReminderTime: fields[6] as String?,
      onboardingComplete: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.sessionDurationMinutes)
      ..writeByte(1)
      ..write(obj.sessionsPerVessel)
      ..writeByte(2)
      ..write(obj.strictMode)
      ..writeByte(3)
      ..write(obj.soundEnabled)
      ..writeByte(4)
      ..write(obj.vesselStyle)
      ..writeByte(5)
      ..write(obj.notificationsEnabled)
      ..writeByte(6)
      ..write(obj.dailyReminderTime)
      ..writeByte(7)
      ..write(obj.onboardingComplete);
  }
}
