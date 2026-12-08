import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';

// Останні показники кожного сенсора і стан підключення до брокера.
class SensorsState {
  SensorsState({
    this.status = SensorConnectionStatus.connecting,
    Map<SensorType, SensorReading> latest = const {},
  }) : latest = Map.unmodifiable(latest);

  final SensorConnectionStatus status;
  final Map<SensorType, SensorReading> latest;

  SensorsState withReading(SensorReading reading) =>
      SensorsState(status: status, latest: {...latest, reading.type: reading});

  SensorsState withStatus(SensorConnectionStatus status) =>
      SensorsState(status: status, latest: latest);
}
