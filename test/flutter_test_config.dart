import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/di/service_locator.dart';

// Глобальне налаштування тестів: перед кожним тестом DI-контейнер
// очищується, щоб singleton-и одного тесту не потрапили в інший.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(sl.reset);
  await testMain();
}
