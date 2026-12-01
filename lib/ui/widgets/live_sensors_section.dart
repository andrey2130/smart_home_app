import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';
import 'package:smart_home_app/ui/presentation/type_ui.dart';
import 'package:smart_home_app/ui/widgets/adaptive_grid.dart';
import 'package:smart_home_app/ui/widgets/section_title.dart';
import 'package:smart_home_app/ui/widgets/sensor_tile.dart';

// Блок «Клімат»: підписується на потік показників від [ISensorService]
// і оновлює плитки в реальному часі.
class LiveSensorsSection extends StatefulWidget {
  const LiveSensorsSection({required this.sensorService, super.key});

  final ISensorService sensorService;

  @override
  State<LiveSensorsSection> createState() => _LiveSensorsSectionState();
}

class _LiveSensorsSectionState extends State<LiveSensorsSection> {
  final Map<SensorType, SensorReading> _latest = {};
  SensorConnectionStatus _status = SensorConnectionStatus.connecting;
  StreamSubscription<SensorReading>? _readingsSub;
  StreamSubscription<SensorConnectionStatus>? _statusSub;

  @override
  void initState() {
    super.initState();
    final service = widget.sensorService;
    _readingsSub = service.readings.listen(
      (reading) => setState(() => _latest[reading.type] = reading),
    );
    _statusSub = service.status.listen(
      (status) => setState(() => _status = status),
    );
    unawaited(service.connect());
  }

  @override
  void dispose() {
    // Обовʼязково закриваємо підписки, щоб уникнути витоків памʼяті.
    unawaited(_readingsSub?.cancel());
    unawaited(_statusSub?.cancel());
    unawaited(widget.sensorService.disconnect());
    super.dispose();
  }

  String get _statusLabel => switch (_status) {
    SensorConnectionStatus.connected => 'MQTT ● онлайн',
    SensorConnectionStatus.connecting => 'MQTT ○ підключення…',
    SensorConnectionStatus.disconnected => 'MQTT ○ офлайн',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title: 'Клімат', trailing: _statusLabel),
        AdaptiveGrid(
          itemHeight: 84,
          minItemWidth: 170,
          children: [
            for (final type in SensorType.values)
              SensorTile(
                type: type,
                value: switch (_latest[type]) {
                  final SensorReading r => type.format(r.value),
                  null => '—',
                },
              ),
          ],
        ),
      ],
    );
  }
}
