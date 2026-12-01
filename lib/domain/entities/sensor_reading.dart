enum SensorType { temperature, humidity, light, power }

// Показник сенсора, отриманий від IoT-пристрою.
class SensorReading {
  const SensorReading({
    required this.type,
    required this.value,
    required this.receivedAt,
  });

  final SensorType type;
  final double value;
  final DateTime receivedAt;
}
