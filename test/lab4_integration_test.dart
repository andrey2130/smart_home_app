import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/data/mqtt/sensor_payload_parser.dart';
import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';

import 'helpers/test_app.dart';

final Finder _offlineBanner = find.byKey(const Key('offlineBanner'));

void main() {
  group('SensorPayloadParser', () {
    final now = DateTime(2026);

    test('decodes plain number and JSON payloads', () {
      final plain = SensorPayloadParser.parse(
        'x/sensor/temperature',
        '23.4',
        now,
      );
      expect(plain?.type, SensorType.temperature);
      expect(plain?.value, 23.4);

      final json = SensorPayloadParser.parse(
        'x/humidity',
        '{"value": 51}',
        now,
      );
      expect(json?.type, SensorType.humidity);
      expect(json?.value, 51);
    });

    test('ignores unknown topics and broken payloads', () {
      expect(SensorPayloadParser.parse('x/pressure', '1', now), isNull);
      expect(SensorPayloadParser.parse('x/light', 'abc', now), isNull);
      expect(SensorPayloadParser.parse('x/light', '{"v": 1}', now), isNull);
    });
  });

  group('Session', () {
    testWidgets('login is blocked without internet', (tester) async {
      final app = await pumpApp(tester, online: false);
      await tester.enterText(
        find.byKey(const Key('loginEmail')),
        'demo@home.ua',
      );
      await tester.enterText(
        find.byKey(const Key('loginPassword')),
        'password1',
      );
      await tapText(tester, 'Увійти');

      expect(find.textContaining('Немає зʼєднання'), findsOneWidget);
      expect(app.auth.current, isNull);
      expect(find.text('Пристрої'), findsNothing);
    });

    testWidgets('logout asks for confirmation', (tester) async {
      final app = await pumpApp(
        tester,
        route: AppRoutes.profile,
        user: demoUser,
      );

      await tapText(tester, 'Вийти');
      expect(find.text('Вийти з акаунта?'), findsOneWidget);
      await tapText(tester, 'Скасувати');
      expect(app.auth.current, isNotNull);

      await tapText(tester, 'Вийти');
      await tapText(tester, 'Вийти');
      expect(app.auth.current, isNull);
      expect(find.text('Увійдіть, щоб керувати своїм домом'), findsOneWidget);
    });
  });

  group('Network awareness', () {
    testWidgets('banner reacts to connectivity changes in real time', (
      tester,
    ) async {
      final app = await pumpApp(tester, route: AppRoutes.main, user: demoUser);
      expect(_offlineBanner, findsNothing);

      app.network.setOnline(false);
      await tester.pumpAndSettle();
      expect(_offlineBanner, findsOneWidget);

      app.network.setOnline(true);
      await tester.pumpAndSettle();
      expect(_offlineBanner, findsNothing);
    });

    testWidgets('offline auto-login opens main screen with warning', (
      tester,
    ) async {
      await pumpApp(
        tester,
        route: AppRoutes.main,
        user: demoUser,
        online: false,
      );
      expect(find.text('Немає інтернету'), findsOneWidget);
      await tapText(tester, 'Зрозуміло');
      expect(_offlineBanner, findsOneWidget);
      expect(find.text('Пристрої'), findsOneWidget);
    });
  });

  group('MQTT', () {
    testWidgets('readings from the stream are shown on the dashboard', (
      tester,
    ) async {
      final app = await pumpApp(tester, route: AppRoutes.main, user: demoUser);
      expect(app.sensors.isConnected, isTrue);
      expect(find.text('MQTT ● онлайн'), findsOneWidget);

      app.sensors
        ..emit(SensorType.temperature, 23.44)
        ..emit(SensorType.humidity, 51);
      // Події стріму доставляються мікротаском — даємо кадру оновитись.
      await tester.pumpAndSettle();
      expect(find.text('23.4 °C'), findsOneWidget);
      expect(find.text('51 %'), findsOneWidget);
    });

    testWidgets('subscriptions are cancelled when screen is disposed', (
      tester,
    ) async {
      final app = await pumpApp(tester, route: AppRoutes.main, user: demoUser);
      expect(app.sensors.hasListeners, isTrue);
      expect(app.network.hasListeners, isTrue);

      // Замінюємо дерево віджетів — MainScreen знищується.
      await tester.pumpWidget(const SizedBox());
      expect(app.sensors.hasListeners, isFalse);
      expect(app.network.hasListeners, isFalse);
      expect(app.sensors.isConnected, isFalse);
    });
  });
}
