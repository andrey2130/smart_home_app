import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/cached_device_repository.dart';
import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/remote/api_error_mapper.dart';
import 'package:smart_home_app/data/remote/dto/device_dto.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/data/remote/remote_device_repository.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';

import 'helpers/fake_http.dart';

AppException _mapStatus(int status, [Object? body]) => ApiErrorMapper.map(
  DioException.badResponse(
    statusCode: status,
    requestOptions: RequestOptions(),
    response: Response(
      requestOptions: RequestOptions(),
      statusCode: status,
      data: body,
    ),
  ),
);

void main() {
  group('JSON parsing (DTO)', () {
    test('Firestore document → DeviceDto → Device', () {
      final device = DeviceDto.fromFirestore(
        firestoreDevice('abc', 'Лампа'),
      ).toEntity();
      expect(device.id, 'abc');
      expect(device.name, 'Лампа');
      expect(device.type, DeviceType.light);
      expect(device.isOn, isTrue);
    });

    test('toFirestore wraps fields with explicit types', () {
      final json = DeviceDto.fromJson(const {
        'id': '1',
        'name': 'Розетка',
        'room': 'Кухня',
        'type': 'socket',
        'isOn': false,
      }).toFirestore();
      final fields = json['fields']! as Map<String, Object?>;
      expect(fields['name'], {'stringValue': 'Розетка'});
      expect(fields['isOn'], {'booleanValue': false});
      expect(fields.containsKey('id'), isFalse);
    });
  });

  group('HTTP errors → user messages', () {
    test('non-2xx statuses are translated, not thrown raw', () {
      expect(_mapStatus(404).message, contains('404'));
      expect(_mapStatus(403).message, contains('403'));
      expect(_mapStatus(401), isA<AuthException>());
      expect(_mapStatus(503), isA<NetworkException>());
      expect(
        _mapStatus(400, {
          'error': {'message': 'EMAIL_EXISTS'},
        }).message,
        'Користувач з таким email вже існує',
      );
    });

    test('no internet becomes NetworkException', () async {
      final api = FirestoreApi(
        fakeDio(FakeHttpAdapter((_) => const FakeResponse.offline())),
      );
      await expectLater(api.list('x'), throwsA(isA<NetworkException>()));
    });
  });

  group('Offline-First cache', () {
    late FakeHttpAdapter server;
    late DeviceCache cache;
    late CachedDeviceRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      cache = DeviceCache(await SharedPreferences.getInstance());
      server = FakeHttpAdapter(
        (_) => FakeResponse(200, {
          'documents': [firestoreDevice('1', 'Лампа')],
        }),
      );
      repo = CachedDeviceRepository(
        RemoteDeviceRepository(FirestoreApi(fakeDio(server))),
        cache,
      );
    });

    test('online: data comes from server and is saved to cache', () async {
      final devices = await repo.getDevices('a@b.ua');
      expect(devices.single.name, 'Лампа');
      expect(server.requests.single.path, 'users/a@b.ua/devices');
      expect(cache.read('a@b.ua')?.single.name, 'Лампа');
    });

    test('offline: last cached data is returned instead of error', () async {
      await repo.getDevices('a@b.ua');
      server.handler = (_) => const FakeResponse.offline();
      final devices = await repo.getDevices('a@b.ua');
      expect(devices.single.name, 'Лампа');
    });

    test('offline without cache: error is shown', () async {
      server.handler = (_) => const FakeResponse.offline();
      await expectLater(
        repo.getDevices('a@b.ua'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('server rejects request (403): cache is not used', () async {
      await repo.getDevices('a@b.ua');
      server.handler = (_) => const FakeResponse(403);
      await expectLater(
        repo.getDevices('a@b.ua'),
        throwsA(isA<AppException>()),
      );
    });

    test('successful change updates the cache', () async {
      await repo.getDevices('a@b.ua');
      server.handler = (_) => FakeResponse(200, firestoreDevice('2', 'Замок'));
      await repo.addDevice('a@b.ua', (
        name: 'Замок',
        room: 'Коридор',
        type: DeviceType.lock,
      ));
      expect(cache.read('a@b.ua')?.map((d) => d.name), ['Лампа', 'Замок']);
    });
  });
}
