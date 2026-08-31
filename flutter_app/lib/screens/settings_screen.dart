import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';

/// Device Settings & Threshold — vibration intensity, battery alerts, behaviour.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _lowBatteryAlert = true;
  bool _pauseOnLowBattery = true;
  int _batteryAlertPct = 25;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sch = state.schedule;

    return Scaffold(
      appBar: AppBar(title: const Text('Device Settings & Threshold')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Motor vibration intensity: ${sch.intensityPct}%',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: sch.intensityPct.toDouble(),
                    min: 20,
                    max: 100,
                    divisions: 8,
                    label: '${sch.intensityPct}%',
                    onChanged: (v) => state.setIntensity(v.round()),
                  ),
                  Text(
                    'Higher intensity breaks up denser, compacted soil but uses '
                    'more battery.',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Low-battery alert'),
                  value: _lowBatteryAlert,
                  onChanged: (v) => setState(() => _lowBatteryAlert = v),
                ),
                if (_lowBatteryAlert)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Alert below $_batteryAlertPct%'),
                        Slider(
                          value: _batteryAlertPct.toDouble(),
                          min: 10,
                          max: 50,
                          divisions: 8,
                          label: '$_batteryAlertPct%',
                          onChanged: (v) =>
                              setState(() => _batteryAlertPct = v.round()),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 0),
                SwitchListTile(
                  title: const Text('Pause cycles on low battery'),
                  subtitle:
                      const Text('Protect the pack by skipping scheduled runs'),
                  value: _pauseOnLowBattery,
                  onChanged: (v) => setState(() => _pauseOnLowBattery = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
