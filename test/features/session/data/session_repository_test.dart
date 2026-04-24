import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:flowstate/core/constants/hive_boxes.dart';
import 'package:flowstate/features/session/data/session_repository.dart';
import 'package:flowstate/models/adapters/hive_adapters.dart';
import 'package:flowstate/models/session_model.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late HiveSessionRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('flow_session_repo_test');
    Hive.init(tempDir.path);
    registerHiveAdapters();
    box = await Hive.openBox<dynamic>(HiveBoxes.sessionsBox);
    repository = HiveSessionRepository(box);
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('save and load sessions', () async {
    final model = SessionModel(
      id: 'abc',
      startedAt: DateTime.now(),
      plannedDurationSeconds: 1500,
      actualDurationSeconds: 1500,
      completed: true,
      label: 'Deep Work',
    );

    await repository.add(model);
    final all = await repository.getAll();

    expect(all.length, 1);
    expect(all.first.id, 'abc');
  });
}
