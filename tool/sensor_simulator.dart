// Симулятор IoT-сенсорів: кожні 2 секунди публікує показники
// у топіки smarthome/ki302-duda/sensor/<type> на брокері HiveMQ.
//
// Запуск з кореня проєкту:
//   dart run tool/sensor_simulator.dart
//
// Альтернатива — MQTT Explorer: підключитися до broker.hivemq.com:1883
// і вручну опублікувати число (наприклад, 23.4) у потрібний топік.
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:smart_home_app/data/mqtt/mqtt_config.dart';

// Стартові значення та межі для кожного сенсора.
const Map<String, (double, double, double)> _sensors = {
  'temperature': (22, 16, 30),
  'humidity': (45, 30, 70),
  'light': (300, 0, 800),
  'power': (1.2, 0.1, 3.5),
};

Future<void> main() async {
  final random = Random();
  final clientId = 'smart_home_simulator_${random.nextInt(1 << 32)}';
  final client = MqttServerClient.withPort(
    MqttConfig.host,
    clientId,
    MqttConfig.port,
  )..keepAlivePeriod = MqttConfig.keepAliveSeconds;

  stdout.writeln('Підключення до ${MqttConfig.host}:${MqttConfig.port}…');
  await client.connect();
  stdout.writeln('Підключено. Публікую у ${MqttConfig.baseTopic}/<sensor>');

  final values = {for (final e in _sensors.entries) e.key: e.value.$1};

  Timer.periodic(const Duration(seconds: 2), (_) {
    for (final MapEntry(key: name, value: (_, min, max)) in _sensors.entries) {
      // Випадкове блукання в межах, щоб значення змінювались плавно.
      final step = (max - min) * 0.03 * (random.nextDouble() * 2 - 1);
      final value = (values[name]! + step).clamp(min, max);
      values[name] = value;

      final payload = value.toStringAsFixed(2);
      final builder = MqttClientPayloadBuilder()..addString(payload);
      client.publishMessage(
        '${MqttConfig.baseTopic}/$name',
        MqttQos.atMostOnce,
        builder.payload!,
      );
      stdout.writeln('→ $name: $payload');
    }
  });
}
