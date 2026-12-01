import 'package:smart_home_app/domain/entities/sensor_reading.dart';

enum SensorConnectionStatus { disconnected, connecting, connected }

// Контракт отримання показників сенсорів у реальному часі.
// Реалізація може працювати через MQTT, WebSocket чи будь-що інше.
abstract interface class ISensorService {
  // Адреса брокера і топік — для відображення користувачу.
  String get source;

  Stream<SensorReading> get readings;

  Stream<SensorConnectionStatus> get status;

  Future<void> connect();

  Future<void> disconnect();
}
