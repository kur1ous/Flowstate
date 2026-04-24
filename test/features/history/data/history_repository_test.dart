import 'package:flutter_test/flutter_test.dart';

import 'package:flowstate/features/history_feature/data/history_repository.dart';
import 'package:flowstate/features/session/data/session_repository.dart';
import 'package:flowstate/models/session_model.dart';

class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository(this.items);

  final List<SessionModel> items;

  @override
  Future<void> add(SessionModel session) async {}

  @override
  Future<void> deleteById(String id) async {}

  @override
  Future<void> deleteCompletedForDate(DateTime date) async {}

  @override
  Future<List<SessionModel>> getAll() async => items;
}

void main() {
  test('grouped history retrieval groups by day', () async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    final repo = HistoryRepository(
      FakeSessionRepository([
        SessionModel(
          id: '1',
          startedAt: now,
          plannedDurationSeconds: 1500,
          actualDurationSeconds: 1500,
          completed: true,
          label: 'A',
        ),
        SessionModel(
          id: '2',
          startedAt: yesterday,
          plannedDurationSeconds: 1500,
          actualDurationSeconds: 800,
          completed: false,
          label: 'B',
        ),
      ]),
    );

    final grouped = await repo.groupedByDay();
    expect(grouped.length, 2);
  });
}

