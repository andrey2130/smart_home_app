import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';
import 'package:smart_home_app/logic/sensors/sensors_state.dart';

export 'package:smart_home_app/domain/services/sensor_service.dart'
    show SensorConnectionStatus;
export 'package:smart_home_app/logic/sensors/sensors_state.dart';

// Перетворює потоки [ISensorService] (MQTT) на стан для UI.
class SensorsCubit extends Cubit<SensorsState> {
  SensorsCubit(this._service) : super(SensorsState());

  final ISensorService _service;
  StreamSubscription<SensorReading>? _readings;
  StreamSubscription<SensorConnectionStatus>? _status;

  void start() {
    _readings = _service.readings.listen(
      (reading) => emit(state.withReading(reading)),
    );
    _status = _service.status.listen(
      (status) => emit(state.withStatus(status)),
    );
    unawaited(_service.connect());
  }

  // Кубіт закривається разом з екраном — підписки скасовуються,
  // зʼєднання з брокером розривається.
  @override
  Future<void> close() async {
    final pending = [
      _service.disconnect(),
      if (_readings case final sub?) sub.cancel(),
      if (_status case final sub?) sub.cancel(),
    ];
    await Future.wait(pending);
    return super.close();
  }
}
