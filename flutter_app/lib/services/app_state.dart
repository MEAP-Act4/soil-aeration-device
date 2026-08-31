import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/aeration_models.dart';
import 'device_connection.dart';

class AppState extends ChangeNotifier {
  final DeviceConnection connection;
  StreamSubscription<Map<String, dynamic>>? _sub;

  AppState(this.connection) {
    _init();
  }

  final PlantProfile profile = PlantProfile();
  final AerationSchedule schedule = AerationSchedule();
  final List<ActivityEntry> activity = [];

  DeviceStatus? status;
  bool _wasAerating = false;

  bool get isMock => connection is MockDeviceConnection;

  Future<void> _init() async {
    await connection.connect();
    _sub = connection.telemetry.listen(_onTelemetry);
  }

  void _onTelemetry(Map<String, dynamic> j) {
    if (j['t'] != 'status') return;
    final s = DeviceStatus.fromJson(j);

    // Log a completed cycle on the falling edge of "aerating".
    if (_wasAerating && !s.aerating) {
      activity.insert(
        0,
        ActivityEntry(
          time: DateTime.now(),
          durationSeconds: schedule.durationSeconds,
          intensityPct: s.intensityPct,
          manual: false,
        ),
      );
      if (activity.length > 100) activity.removeLast();
    }
    _wasAerating = s.aerating;
    status = s;
    notifyListeners();
  }

  Future<void> aerateNow() async {
    await connection.send('DUR:${schedule.durationSeconds}');
    await connection.send('AERATE:ON');
    activity.insert(
      0,
      ActivityEntry(
        time: DateTime.now(),
        durationSeconds: schedule.durationSeconds,
        intensityPct: schedule.intensityPct,
        manual: true,
      ),
    );
    notifyListeners();
  }

  Future<void> stopAeration() async {
    await connection.send('AERATE:OFF');
  }

  Future<void> setIntensity(int pct) async {
    schedule.intensityPct = pct;
    await connection.send('INTENSITY:$pct');
    notifyListeners();
  }

  void updateProfile() => notifyListeners();
  void updateSchedule() => notifyListeners();

  int get cyclesToday => activity
      .where((a) =>
          a.time.day == DateTime.now().day &&
          a.time.month == DateTime.now().month)
      .length;

  @override
  void dispose() {
    _sub?.cancel();
    connection.dispose();
    super.dispose();
  }
}
