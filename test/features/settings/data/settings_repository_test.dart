import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:flowstate/core/constants/hive_boxes.dart';
import 'package:flowstate/features/settings/data/settings_repository.dart';
import 'package:flowstate/models/adapters/hive_adapters.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late HiveSettingsRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('flow_settings_test');
    Hive.init(tempDir.path);
    registerHiveAdapters();
    box = await Hive.openBox<dynamic>(HiveBoxes.settingsBox);
    repository = HiveSettingsRepository(box);
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('load returns defaults when empty', () async {
    final settings = await repository.load();

    expect(settings.sessionDurationMinutes, 25);
    expect(settings.sessionsPerVessel, 6);
    expect(settings.onboardingComplete, false);
  });
}
