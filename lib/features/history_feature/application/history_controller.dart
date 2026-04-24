import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/session_model.dart';
import '../../session/application/session_controller.dart';
import '../../session/data/session_repository.dart';
import '../data/history_repository.dart';

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, Map<DateTime, List<SessionModel>>>(
  HistoryController.new,
);

class HistoryController
    extends AsyncNotifier<Map<DateTime, List<SessionModel>>> {
  @override
  Future<Map<DateTime, List<SessionModel>>> build() {
    return ref.read(historyRepositoryProvider).groupedByDay();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await ref.read(historyRepositoryProvider).groupedByDay());
  }

  Future<void> delete(String id) async {
    await ref.read(sessionRepositoryProvider).deleteById(id);
    await refresh();
    ref.read(sessionControllerProvider.notifier).onForegrounded();
  }
}

