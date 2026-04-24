import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/hive_boxes.dart';
import '../../../models/settings_model.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return HiveSettingsRepository(Hive.box<dynamic>(HiveBoxes.settingsBox));
});

abstract class SettingsRepository {
  Future<SettingsModel> load();
  Future<void> save(SettingsModel settings);
}

class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._box);

  final Box<dynamic> _box;

  @override
  Future<SettingsModel> load() async {
    final existing = _box.get(HiveBoxes.settingsKey);
    if (existing is SettingsModel) {
      return existing;
    }

    final defaults = SettingsModel.defaults();
    await save(defaults);
    return defaults;
  }

  @override
  Future<void> save(SettingsModel settings) {
    return _box.put(HiveBoxes.settingsKey, settings);
  }
}
