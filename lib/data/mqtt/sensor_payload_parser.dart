import 'dart:convert';

import 'package:smart_home_app/domain/entities/sensor_reading.dart';

// Декодує MQTT-повідомлення у [SensorReading].
// Тип сенсора береться з останнього сегмента топіка,
// payload — число (`22.5`) або JSON (`{"value": 22.5}`).
abstract final class SensorPayloadParser {
  static SensorReading? parse(String topic, String payload, DateTime now) {
    final type = _typeFromTopic(topic);
    final value = _valueFromPayload(payload.trim());
    if (type == null || value == null) return null;
    return SensorReading(type: type, value: value, receivedAt: now);
  }

  static SensorType? _typeFromTopic(String topic) {
    final name = topic.split('/').last;
    for (final type in SensorType.values) {
      if (type.name == name) return type;
    }
    return null;
  }

  static double? _valueFromPayload(String payload) {
    final plain = double.tryParse(payload);
    if (plain != null) return plain;
    try {
      final json = jsonDecode(payload);
      if (json is Map && json['value'] is num) {
        return (json['value'] as num).toDouble();
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
