// Data models for the Soil Aeration Device.

class PlantProfile {
  String species;
  String soilType; // e.g. High clay, Dense topsoil, Loam
  int irrigationTimesPerDay;

  PlantProfile({
    this.species = 'Tomato',
    this.soilType = 'Dense topsoil',
    this.irrigationTimesPerDay = 2,
  });
}

/// A scheduled aeration cycle definition.
class AerationSchedule {
  int durationSeconds; // how long each vibration cycle runs
  int leadTimeMinutes; // aerate N minutes before watering
  int intensityPct; // motor vibration intensity 0..100
  List<String> wateringTimes; // "HH:mm" watering times

  AerationSchedule({
    this.durationSeconds = 120,
    this.leadTimeMinutes = 10,
    this.intensityPct = 70,
    List<String>? wateringTimes,
  }) : wateringTimes = wateringTimes ?? ['06:00', '17:00'];
}

/// A completed or in-progress aeration activity.
class ActivityEntry {
  final DateTime time;
  final int durationSeconds;
  final int intensityPct;
  final bool manual;

  const ActivityEntry({
    required this.time,
    required this.durationSeconds,
    required this.intensityPct,
    required this.manual,
  });
}

/// Live device status streamed from the controller.
class DeviceStatus {
  final bool aerating;
  final int batteryPct;
  final bool solarCharging;
  final int secondsToNextCycle;
  final int intensityPct;

  const DeviceStatus({
    required this.aerating,
    required this.batteryPct,
    required this.solarCharging,
    required this.secondsToNextCycle,
    required this.intensityPct,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> j) => DeviceStatus(
        aerating: (j['aerating'] as bool?) ?? false,
        batteryPct: (j['bat'] as num?)?.toInt() ?? 100,
        solarCharging: (j['solar'] as bool?) ?? false,
        secondsToNextCycle: (j['next'] as num?)?.toInt() ?? 0,
        intensityPct: (j['intensity'] as num?)?.toInt() ?? 70,
      );
}
