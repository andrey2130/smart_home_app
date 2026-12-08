import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/di/logic_module.dart';
import 'package:smart_home_app/di/service_locator.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/smart_home_app.dart';

import '../fakes/fake_repositories.dart';
import '../fakes/fake_services.dart';

const User demoUser = User(name: 'Demo User', email: 'demo@home.ua');

// Реєструє фейкові реалізації в DI-контейнері замість шару даних.
// Кубіти беруться з того самого logic-модуля, що й у застосунку.
class TestApp {
  TestApp({User? user, bool online = true})
    : auth = FakeAuthRepository(current: user),
      network = FakeNetworkService(online: online) {
    sl
      ..registerSingleton<IAuthRepository>(auth)
      ..registerSingleton<IDeviceRepository>(devices)
      ..registerSingleton<INetworkService>(network)
      ..registerSingleton<ISensorService>(sensors)
      ..registerSingleton<IFlashlightService>(flashlight);
    registerLogicModule(sl);
    // Те саме, що автологін у main(): сесія відома до старту UI.
    if (user != null) session.signedIn(user);
  }

  final FakeAuthRepository auth;
  final FakeDeviceRepository devices = FakeDeviceRepository();
  final FakeNetworkService network;
  final FakeSensorService sensors = FakeSensorService();
  final FakeFlashlightService flashlight = FakeFlashlightService();

  SessionCubit get session => sl<SessionCubit>();

  Widget widget(String route) => SmartHomeApp(
    session: session,
    router: AppRoutes.createRouter(initialLocation: route),
  );
}

Future<TestApp> pumpApp(
  WidgetTester tester, {
  String route = AppRoutes.login,
  User? user,
  bool online = true,
  Size size = const Size(375, 667),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = TestApp(user: user, online: online);
  await tester.pumpWidget(app.widget(route));
  await tester.pumpAndSettle();
  return app;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}
