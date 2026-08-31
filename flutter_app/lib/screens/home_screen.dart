import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Home Dashboard — status, countdown to next cycle, battery, Aerate Now.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.status;
    final aerating = s?.aerating ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AeroRoot'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
                child: Text(state.isMock ? 'SIM' : 'LIVE',
                    style: const TextStyle(fontSize: 12))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: aerating
                    ? [AppTheme.running, const Color(0xFF66BB6A)]
                    : [AppTheme.soil, const Color(0xFF8D6E63)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(aerating ? Icons.vibration : Icons.grass,
                    color: Colors.white, size: 48),
                const SizedBox(height: 8),
                Text(
                  aerating ? 'Aerating soil…' : 'Idle',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  aerating
                      ? 'Vibration intensity ${s?.intensityPct ?? 0}%'
                      : 'Next cycle in ${s?.secondsToNextCycle ?? '--'} s',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _stat(Icons.battery_full, 'Battery',
                    '${s?.batteryPct ?? '--'}%',
                    (s?.batteryPct ?? 100) < 25 ? Colors.red : AppTheme.running),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _stat(
                    (s?.solarCharging ?? false)
                        ? Icons.wb_sunny
                        : Icons.wb_cloudy,
                    'Solar',
                    (s?.solarCharging ?? false) ? 'Charging' : 'Idle',
                    Colors.orange),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _stat(Icons.repeat, 'Cycles today',
                    '${state.cyclesToday}', AppTheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (aerating)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              icon: const Icon(Icons.stop),
              label: const Text('Stop aeration'),
              onPressed: state.stopAeration,
            )
          else
            FilledButton.icon(
              icon: const Icon(Icons.play_circle),
              label: Text('Aerate now (${state.schedule.durationSeconds}s)'),
              onPressed: state.aerateNow,
            ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              Text(label,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
}
