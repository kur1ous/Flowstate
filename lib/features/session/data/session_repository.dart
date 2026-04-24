import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/hive_boxes.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/session_model.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return HiveSessionRepository(Hive.box<dynamic>(HiveBoxes.sessionsBox));
});

abstract class SessionRepository {
  Future<void> add(SessionModel session);
  Future<List<SessionModel>> getAll();
  Future<void> deleteById(String id);
  Future<void> deleteCompletedForDate(DateTime date);
}

class HiveSessionRepository implements SessionRepository {
  HiveSessionRepository(this._box);

  final Box<dynamic> _box;

  @override
  Future<void> add(SessionModel session) {
    return _box.put(session.id, session);
  }

  @override
  Future<List<SessionModel>> getAll() async {
    final values = _box.values.whereType<SessionModel>().toList();
    values.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return values;
  }

  @override
  Future<void> deleteById(String id) {
    return _box.delete(id);
  }

  @override
  Future<void> deleteCompletedForDate(DateTime date) async {
    final keysToDelete = <dynamic>[];

    for (final key in _box.keys) {
      final value = _box.get(key);
      if (value is SessionModel && value.completed && isSameLocalDate(value.startedAt, date)) {
        keysToDelete.add(key);
      }
    }

    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
  }
}
