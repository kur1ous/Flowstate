import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/session_model.dart';
import '../../session/data/session_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.read(sessionRepositoryProvider));
});

class HistoryRepository {
  HistoryRepository(this._sessionRepository);

  final SessionRepository _sessionRepository;

  Future<Map<DateTime, List<SessionModel>>> groupedByDay() async {
    final sessions = await _sessionRepository.getAll();
    final grouped = <DateTime, List<SessionModel>>{};

    for (final session in sessions) {
      final key = startOfLocalDay(session.startedAt);
      grouped.putIfAbsent(key, () => []).add(session);
    }

    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final ordered = <DateTime, List<SessionModel>>{};
    for (final key in keys) {
      ordered[key] = grouped[key]!;
    }

    return ordered;
  }
}
