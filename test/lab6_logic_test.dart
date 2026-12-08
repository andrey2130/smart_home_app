import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/di/service_locator.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/logic/auth/auth_form_cubit.dart';
import 'package:smart_home_app/logic/devices/devices_cubit.dart';
import 'package:smart_home_app/logic/profile/profile_cubit.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';

import 'helpers/test_app.dart';

void main() {
  group('DI container', () {
    test('API, repositories and services are singletons', () async {
      SharedPreferences.setMockInitialValues({});
      await initDependencies();
      expect(identical(sl<FirestoreApi>(), sl<FirestoreApi>()), isTrue);
      expect(identical(sl<IAuthRepository>(), sl<IAuthRepository>()), isTrue);
      expect(
        identical(sl<IDeviceRepository>(), sl<IDeviceRepository>()),
        isTrue,
      );
      expect(identical(sl<SessionCubit>(), sl<SessionCubit>()), isTrue);
      // Кубіти екранів — нові для кожного екрана.
      expect(identical(sl<DevicesCubit>(), sl<DevicesCubit>()), isFalse);
    });
  });

  group('SessionCubit', () {
    test('restore: Loading → Authenticated / Unauthenticated', () async {
      final app = TestApp();
      app.auth.current = demoUser;
      final states = <SessionState>[];
      final sub = app.session.stream.listen(states.add);
      await app.session.restore();
      expect(states.first, isA<SessionLoading>());
      expect(app.session.user?.email, demoUser.email);

      await app.session.logout();
      expect(app.session.state, isA<SessionUnauthenticated>());
      expect(app.auth.current, isNull);
      await sub.cancel();
    });
  });

  group('AuthFormCubit', () {
    test('offline login fails without calling repository', () async {
      final app = TestApp(online: false);
      final cubit = sl<AuthFormCubit>();
      await cubit.login(email: 'demo@home.ua', password: 'password1');
      expect(cubit.state, isA<AuthFormFailure>());
      expect(app.session.user, isNull);
    });

    test('successful login updates global session', () async {
      final app = TestApp();
      final cubit = sl<AuthFormCubit>();
      await cubit.login(email: 'demo@home.ua', password: 'password1');
      expect(cubit.state, isA<AuthFormSuccess>());
      expect(app.session.state, isA<SessionAuthenticated>());
    });
  });

  group('DevicesCubit', () {
    late TestApp app;
    late DevicesCubit cubit;

    setUp(() {
      app = TestApp(user: demoUser);
      cubit = sl<DevicesCubit>();
    });

    List<Device> devices() => (cubit.state as DevicesLoaded).devices;

    test('load: Loading → Loaded / Error', () async {
      expect(cubit.state, isA<DevicesLoading>());
      await cubit.load();
      expect(devices(), hasLength(2));

      app.devices.error = const NetworkException();
      await cubit.load();
      expect(cubit.state, isA<DevicesError>());
    });

    test('add, edit, delete emit new immutable lists', () async {
      await cubit.load();
      final before = devices();
      const draft = (name: 'Лампа', room: 'Кухня', type: DeviceType.light);
      await cubit.add(draft);
      expect(devices(), hasLength(3));
      expect(before, hasLength(2));
      expect(() => devices().add(before.first), throwsUnsupportedError);

      final lamp = devices().last;
      await cubit.edit(lamp, (name: 'Торшер', room: 'Кухня', type: lamp.type));
      expect(devices().last.name, 'Торшер');

      await cubit.delete(devices().last);
      expect(devices(), hasLength(2));
      expect((cubit.state as DevicesLoaded).notice?.isError, isFalse);
    });

    test('failed toggle rolls back and reports error', () async {
      await cubit.load();
      app.devices
        ..error = const AppException('403')
        ..failWrites = true;
      await cubit.toggle(devices().first, isOn: true);
      expect(devices().first.isOn, isFalse);
      expect((cubit.state as DevicesLoaded).notice?.message, '403');
    });
  });

  test('ProfileCubit pushes updated user into session', () async {
    final app = TestApp(user: demoUser);
    final cubit = sl<ProfileCubit>();
    await cubit.save((name: 'New Name', phone: null, address: 'Львів'));
    expect(cubit.state, isA<ProfileSaved>());
    expect(app.session.user?.name, 'New Name');
  });
}
