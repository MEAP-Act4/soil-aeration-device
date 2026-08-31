import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';

/// Timer & Schedule Configuration — duration, pre-watering lead time, times.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sch = state.schedule;

    return Scaffold(
      appBar: AppBar(title: const Text('Timer & Schedule')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aeration duration: ${sch.durationSeconds}s',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: sch.durationSeconds.toDouble(),
                    min: 30,
                    max: 300,
                    divisions: 9,
                    label: '${sch.durationSeconds}s',
                    onChanged: (v) {
                      sch.durationSeconds = v.round();
                      state.updateSchedule();
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('Aerate ${sch.leadTimeMinutes} min before watering',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: sch.leadTimeMinutes.toDouble(),
                    min: 0,
                    max: 30,
                    divisions: 6,
                    label: '${sch.leadTimeMinutes} min',
                    onChanged: (v) {
                      sch.leadTimeMinutes = v.round();
                      state.updateSchedule();
                    },
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Watering times',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () async {
                          final t = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now());
                          if (t != null) {
                            sch.wateringTimes.add(
                                '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
                            state.updateSchedule();
                          }
                        },
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: sch.wateringTimes
                        .map((t) => Chip(
                              label: Text(t),
                              onDeleted: () {
                                sch.wateringTimes.remove(t);
                                state.updateSchedule();
                              },
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The controller runs an aeration cycle ${sch.leadTimeMinutes} '
                    'minutes before each watering time above.',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
