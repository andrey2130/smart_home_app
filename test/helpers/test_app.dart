import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/di/app_dependencies.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/main.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';

import '../fakes/fake_repositories.dart';
import '../fakes/fake_services.dart';

const User demoUser = User(name: 'Demo User', email: 'demo@home.ua');

// Усі фейкові залежності запущеного в тесті застосунку.
class TestApp {
  TestApp({User? user, bool online = true})
    : auth = FakeAuthRepository(current: user),
      network = FakeNetworkService(online: online);

  final FakeAuthRepository auth;
  final FakeDeviceRepository devices = FakeDeviceRepository();
  final FakeNetworkService network;
  final FakeSensorService sensors = FakeSensorService();

  AppDependencies get deps => AppDependencies(
    authRepository: auth,
    deviceRepository: devices,
    networkService: network,
    sensorService: sensors,
  );

  Widget widget(String route) => SmartHomeApp(
    router: AppRoutes.createRouter(deps, initialLocation: route),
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
  await tester.pumpWidget(
    SmartHomeApp(
      router: AppRoutes.createRouter(app.deps, initialLocation: route),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}
