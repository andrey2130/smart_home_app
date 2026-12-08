import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/data/device/plugin_flashlight_service.dart';
import 'package:smart_home_app/di/service_locator.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';

import 'helpers/test_app.dart';

final Finder _avatar = find.byKey(const Key('profileAvatar'));

Matcher _unsupported() => isA<FlashlightUnavailableException>().having(
  (e) => e.isPlatformUnsupported,
  'isPlatformUnsupported',
  isTrue,
);

void main() {
  group('Easter egg in profile', () {
    testWidgets('long press on avatar toggles flashlight', (tester) async {
      final app = await pumpApp(
        tester,
        route: AppRoutes.profile,
        user: demoUser,
      );
      await tester.longPress(_avatar);
      await tester.pumpAndSettle();
      expect(app.flashlight.isOn, isTrue);
      expect(find.text('Ліхтарик увімкнено'), findsOneWidget);

      await tester.longPress(_avatar);
      await tester.pumpAndSettle();
      expect(app.flashlight.isOn, isFalse);
      expect(find.text('Ліхтарик вимкнено'), findsOneWidget);
    });

    testWidgets('unsupported platform shows warning dialog, no crash', (
      tester,
    ) async {
      final app = TestApp(user: demoUser);
      app.flashlight.error = const FlashlightUnavailableException(
        'Ліхтарик працює лише на Android.',
        isPlatformUnsupported: true,
      );
      await tester.pumpWidget(app.widget(AppRoutes.profile));
      await tester.pumpAndSettle();

      await tester.longPress(_avatar);
      await tester.pumpAndSettle();
      expect(find.text('Платформа не підтримується'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Зрозуміло'));
      await tester.pumpAndSettle();
      expect(find.text('Профіль'), findsOneWidget);
    });
  });

  test('closing the screen turns the flashlight off', () async {
    final app = TestApp(user: demoUser);
    final cubit = sl<FlashlightCubit>();
    await cubit.toggle();
    expect(app.flashlight.isOn, isTrue);
    await cubit.close();
    expect(app.flashlight.isOn, isFalse);
  });

  group('PluginFlashlightService (real plugin, no native side)', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('iOS: plugin refuses before reaching native code', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      const service = PluginFlashlightService();
      await expectLater(service.toggle(), throwsA(_unsupported()));
      await service.turnOff();
    });

    test('Android without native plugin (tests, emulator) is safe', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await expectLater(
        const PluginFlashlightService().toggle(),
        throwsA(_unsupported()),
      );
    });
  });
}
