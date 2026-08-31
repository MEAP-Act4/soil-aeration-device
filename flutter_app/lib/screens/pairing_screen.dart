import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/device_connection.dart';
import '../theme/app_theme.dart';

/// Device Pairing — connect the soil aerator controller to the phone.
class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final connected = state.connection.isConnected;

    return Scaffold(
      appBar: AppBar(title: const Text('Device Pairing')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (connected ? AppTheme.running : AppTheme.idle)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(connected ? Icons.link : Icons.link_off,
                  color: connected ? AppTheme.running : AppTheme.idle),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(connected ? 'Connected' : 'Not connected',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(state.connection.deviceName,
                        style: TextStyle(color: Colors.grey.shade700)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Available devices',
              style: TextStyle(fontWeight: FontWeight.w600)),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bluetooth, color: AppTheme.primary),
              title: Text(state.connection.deviceName),
              subtitle: Text(
                  kUseRealBluetooth ? 'HC-05 SPP' : 'Simulated (mock mode)'),
              trailing: connected
                  ? const Icon(Icons.check_circle, color: AppTheme.running)
                  : const Icon(Icons.chevron_right),
              onTap: () => state.connection.connect(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.green.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'To connect real hardware: wire the HC-05 to the Uno (see arduino/ '
                'README), pair it in Android Bluetooth settings, add '
                'flutter_bluetooth_serial, and set kUseRealBluetooth = true.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
