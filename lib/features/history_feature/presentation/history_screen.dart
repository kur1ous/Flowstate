import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/history_controller.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Could not load history: $error')),
        data: (grouped) {
          if (grouped.isEmpty) {
            return const Center(child: Text('No sessions yet. Start your first flow.'));
          }

          return ListView(
            children: grouped.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      _formatDate(entry.key),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ...entry.value.map((session) {
                    final mins = (session.actualDurationSeconds / 60).round();
                    final status = session.completed ? 'Completed' : 'Abandoned';

                    return Dismissible(
                      key: ValueKey(session.id),
                      background: Container(color: Colors.red.shade300),
                      onDismissed: (_) {
                        ref.read(historyControllerProvider.notifier).delete(session.id);
                      },
                      child: ListTile(
                        title: Text(session.label),
                        subtitle: Text('${_formatTime(session.startedAt)} • ${mins}m'),
                        trailing: Text(status),
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
