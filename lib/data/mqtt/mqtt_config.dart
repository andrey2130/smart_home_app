// Налаштування підключення до MQTT-брокера.
abstract final class MqttConfig {
  static const String host = 'broker.hivemq.com';
  static const int port = 1883;
  static const int keepAliveSeconds = 20;

  // Унікальний префікс, щоб на публічному брокері не змішатися з іншими.
  // Повні топіки: smarthome/ki302-duda/sensor/temperature, .../humidity тощо.
  static const String baseTopic = 'smarthome/ki302-duda/sensor';

  // `+` — wildcard на один рівень: підписка на всі сенсори одразу.
  static const String subscribeTopic = '$baseTopic/+';
}
