import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Soil Health & Activity Logs — historical aeration cycles.
class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activity = state.activity;

    return Scaffold(
      appBar: AppBar(title: const Text('Soil Health & Activity')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _summary('Cycles today', '${state.cyclesToday}',
                      Icons.today, AppTheme.primary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _summary('Total logged', '${activity.length}',
                      Icons.history, AppTheme.soil),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Expanded(
            child: activity.isEmpty
                ? const Center(child: Text('No aeration cycles logged yet.'))
                : ListView.separated(
                    itemCount: activity.length,
                    separatorBuilder: (_, __) => const Divider(height: 0),
                    itemBuilder: (_, i) {
                      final a = activity[i];
                      return ListTile(
                        leading: Icon(
                          a.manual ? Icons.touch_app : Icons.schedule,
                          color: AppTheme.running,
                        ),
                        title: Text(a.manual
                            ? 'Manual cycle'
                            : 'Scheduled cycle'),
                        subtitle: Text(
                            '${a.durationSeconds}s @ ${a.intensityPct}% intensity'),
                        trailing: Text(
                          '${a.time.hour.toString().padLeft(2, '0')}:${a.time.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summary(String label, String value, IconData icon, Color color) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(label,
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
        ),
      );
}
