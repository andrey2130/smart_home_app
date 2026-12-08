import 'dart:async';

import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/domain/repositories/session_storage.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';

// Керована з тесту мережа: setOnline() імітує вмикання/вимикання Wi-Fi.
class FakeNetworkService implements INetworkService {
  FakeNetworkService({this.online = true});

  bool online;
  final StreamController<bool> _controller = StreamController.broadcast();

  bool get hasListeners => _controller.hasListener;

  void setOnline(bool value) {
    online = value;
    _controller.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;
}

// Імітація MQTT: emit() — ніби прийшло повідомлення від брокера.
class FakeSensorService implements ISensorService {
  final StreamController<SensorReading> _readings =
      StreamController.broadcast();
  final StreamController<SensorConnectionStatus> _status =
      StreamController.broadcast();

  bool isConnected = false;

  bool get hasListeners => _readings.hasListener || _status.hasListener;

  void emit(SensorType type, double value) => _readings.add(
    SensorReading(type: type, value: value, receivedAt: DateTime(2026)),
  );

  @override
  String get source => 'fake-broker · test/sensor/+';

  @override
  Stream<SensorReading> get readings => _readings.stream;

  @override
  Stream<SensorConnectionStatus> get status => _status.stream;

  @override
  Future<void> connect() async {
    isConnected = true;
    _status.add(SensorConnectionStatus.connected);
  }

  @override
  Future<void> disconnect() async {
    isConnected = false;
    _status.add(SensorConnectionStatus.disconnected);
  }
}

class FakeSessionStorage implements ISessionStorage {
  String? _email;

  @override
  Future<String?> readSession() async => _email;

  @override
  Future<void> saveSession(String email) async => _email = email;

  @override
  Future<void> clearSession() async => _email = null;
}

// Ліхтарик без заліза: error імітує iOS чи пристрій без спалаху.
class FakeFlashlightService implements IFlashlightService {
  bool isOn = false;
  FlashlightUnavailableException? error;

  @override
  Future<bool> toggle() async {
    final error = this.error;
    if (error != null) throw error;
    return isOn = !isOn;
  }

  @override
  Future<void> turnOff() async => isOn = false;
}
