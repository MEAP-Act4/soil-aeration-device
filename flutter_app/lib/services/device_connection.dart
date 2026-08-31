import 'dart:async';
import 'dart:convert';
import 'dart:math';

const bool kUseRealBluetooth = false;

/// Transport abstraction: the aerator controller streams status JSON; the app
/// sends commands (AERATE:ON, DUR:120, INTENSITY:70).
abstract class DeviceConnection {
  Stream<Map<String, dynamic>> get telemetry;
  bool get isConnected;
  String get deviceName;
  Future<void> connect();
  Future<void> disconnect();
  Future<void> send(String command);
  void dispose();
}

/// Simulated aerator controller with a countdown to the next cycle and a
/// battery that drains while running / recharges on solar.
class MockDeviceConnection implements DeviceConnection {
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  final _rng = Random();
  Timer? _timer;
  bool _connected = false;

  bool _aerating = false;
  int _battery = 88;
  int _next = 45; // seconds to next scheduled cycle (compressed for demo)
  int _intensity = 70;
  int _runRemaining = 0;

  @override
  Stream<Map<String, dynamic>> get telemetry => _controller.stream;

  @override
  bool get isConnected => _connected;

  @override
  String get deviceName => 'AeroRoot-SIM';

  @override
  Future<void> connect() async {
    if (_connected) return;
    _connected = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_aerating) {
      _runRemaining--;
      _battery = (_battery - 1).clamp(0, 100);
      if (_runRemaining <= 0) _aerating = false;
    } else {
      _next--;
      if (_rng.nextDouble() < 0.3) _battery = (_battery + 1).clamp(0, 100);
      if (_next <= 0) {
        _startCycle(30); // auto scheduled cycle
      }
    }
    _emit();
  }

  void _startCycle(int seconds) {
    _aerating = true;
    _runRemaining = seconds;
    _next = 60; // reset countdown for next demo cycle
  }

  void _emit() {
    _controller.add({
      't': 'status',
      'aerating': _aerating,
      'bat': _battery,
      'solar': !_aerating,
      'next': _aerating ? 0 : _next,
      'intensity': _intensity,
    });
  }

  @override
  Future<void> send(String command) async {
    final cmd = command.trim().toUpperCase();
    if (cmd == 'AERATE:ON') _startCycle(_runRemaining > 0 ? _runRemaining : 30);
    if (cmd == 'AERATE:OFF') {
      _aerating = false;
      _runRemaining = 0;
    }
    if (cmd.startsWith('INTENSITY:')) {
      _intensity = int.tryParse(cmd.substring(10)) ?? _intensity;
    }
    _emit();
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}

/// Real HC-05 SPP template.
class BluetoothDeviceConnection implements DeviceConnection {
  final String address;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  final _buffer = StringBuffer();
  bool _connected = false;

  BluetoothDeviceConnection(this.address);

  @override
  Stream<Map<String, dynamic>> get telemetry => _controller.stream;

  @override
  bool get isConnected => _connected;

  @override
  String get deviceName => 'HC-05 ($address)';

  @override
  Future<void> connect() async {
    throw UnimplementedError('Add flutter_bluetooth_serial to enable.');
  }

  // ignore: unused_element
  void _onData(String chunk) {
    _buffer.write(chunk);
    final lines = _buffer.toString().split('\n');
    for (var i = 0; i < lines.length - 1; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      try {
        _controller.add(jsonDecode(line) as Map<String, dynamic>);
      } catch (_) {}
    }
    _buffer
      ..clear()
      ..write(lines.last);
  }

  @override
  Future<void> send(String command) async {}

  @override
  Future<void> disconnect() async => _connected = false;

  @override
  void dispose() => _controller.close();
}
