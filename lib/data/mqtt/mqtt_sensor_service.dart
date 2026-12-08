import 'dart:async';
import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:smart_home_app/data/mqtt/mqtt_config.dart';
import 'package:smart_home_app/data/mqtt/sensor_payload_parser.dart';
import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';

// Реалізація [ISensorService] через MQTT (mqtt_client).
// Уся робота з протоколом ізольована тут — віджети отримують лише
// готові [SensorReading] через потік.
class MqttSensorService implements ISensorService {
  MqttSensorService();

  final StreamController<SensorReading> _readings =
      StreamController.broadcast();
  final StreamController<SensorConnectionStatus> _status =
      StreamController.broadcast();

  static const Duration _retryDelay = Duration(seconds: 5);

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;
  Timer? _retryTimer;

  // true, поки хтось очікує дані (між connect() і disconnect()).
  bool _isActive = false;

  @override
  String get source => '${MqttConfig.host} · ${MqttConfig.subscribeTopic}';

  @override
  Stream<SensorReading> get readings => _readings.stream;

  @override
  Stream<SensorConnectionStatus> get status => _status.stream;

  @override
  Future<void> connect() async {
    _isActive = true;
    await _tryConnect();
  }

  Future<void> _tryConnect() async {
    if (!_isActive || _client != null) return;
    // Client ID має бути унікальним для кожного підключення до брокера.
    final clientId = 'smart_home_${Random().nextInt(1 << 32)}';
    final client =
        MqttServerClient.withPort(MqttConfig.host, clientId, MqttConfig.port)
          ..logging(on: false)
          ..keepAlivePeriod = MqttConfig.keepAliveSeconds
          ..autoReconnect = true
          ..resubscribeOnAutoReconnect = true
          ..onConnected = (() => _setStatus(SensorConnectionStatus.connected))
          ..onAutoReconnect = (() =>
              _setStatus(SensorConnectionStatus.connecting))
          ..onAutoReconnected = (() =>
              _setStatus(SensorConnectionStatus.connected))
          ..onDisconnected = (() =>
              _setStatus(SensorConnectionStatus.disconnected))
          ..connectionMessage = MqttConnectMessage()
              .withClientIdentifier(clientId)
              .startClean();
    _client = client;

    _setStatus(SensorConnectionStatus.connecting);
    var connected = false;
    try {
      await client.connect();
      connected =
          client.connectionStatus?.state == MqttConnectionState.connected;
    } on Exception {
      connected = false;
    }
    // Поки чекали на брокер, сервіс могли зупинити (вихід з екрана).
    if (_client != client) return;

    if (!connected) {
      // Немає мережі або брокер недоступний — пробуємо ще раз пізніше.
      await _closeClient();
      _setStatus(SensorConnectionStatus.disconnected);
      if (_isActive) _retryTimer = Timer(_retryDelay, _tryConnect);
      return;
    }

    client.subscribe(MqttConfig.subscribeTopic, MqttQos.atMostOnce);
    _updatesSub = client.updates?.listen(_onMessages);
  }

  void _onMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final message in messages) {
      final publish = message.payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        publish.payload.message,
      );
      final reading = SensorPayloadParser.parse(
        message.topic,
        payload,
        DateTime.now(),
      );
      if (reading != null) _readings.add(reading);
    }
  }

  @override
  Future<void> disconnect() async {
    _isActive = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _closeClient();
    _setStatus(SensorConnectionStatus.disconnected);
  }

  Future<void> _closeClient() async {
    await _updatesSub?.cancel();
    _updatesSub = null;
    final client = _client;
    _client = null;
    if (client != null) {
      client
        ..autoReconnect = false
        ..disconnect();
    }
  }

  void _setStatus(SensorConnectionStatus status) {
    if (!_status.isClosed) _status.add(status);
  }
}
