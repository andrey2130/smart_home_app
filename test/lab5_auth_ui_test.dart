import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/local/token_storage.dart';
import 'package:smart_home_app/data/remote/auth_interceptor.dart';
import 'package:smart_home_app/data/remote/dto/auth_session_dto.dart';
import 'package:smart_home_app/data/remote/dto/user_profile_dto.dart';
import 'package:smart_home_app/data/remote/firebase_auth_api.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/data/remote/remote_auth_repository.dart';
import 'package:smart_home_app/domain/errors.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';

import 'helpers/fake_http.dart';
import 'helpers/test_app.dart';

class _MemoryTokens implements ITokenStorage {
  AuthSessionDto? session = const AuthSessionDto(
    email: 'a@b.ua',
    idToken: 'old-jwt',
    refreshToken: 'refresh',
  );

  @override
  Future<AuthSessionDto?> read() async => session;

  @override
  Future<void> save(AuthSessionDto value) async => session = value;

  @override
  Future<void> clear() async => session = null;
}

void main() {
  late _MemoryTokens tokens;
  late FakeHttpAdapter firestore;
  late FakeHttpAdapter tokenServer;
  late FirestoreApi api;
  // Заголовок Authorization кожного запиту в момент відправки.
  late List<Object?> sentJwt;

  setUp(() {
    tokens = _MemoryTokens();
    tokenServer = FakeHttpAdapter(
      (_) => const FakeResponse(200, {
        'id_token': 'new-jwt',
        'refresh_token': 'refresh-2',
      }),
    );
    final authApi = FirebaseAuthApi(tokenDio: fakeDio(tokenServer));
    sentJwt = [];
    firestore = FakeHttpAdapter((request) {
      final jwt = request.headers['Authorization'];
      sentJwt.add(jwt);
      return jwt == 'Bearer new-jwt'
          ? const FakeResponse(200, {'documents': <Object?>[]})
          : const FakeResponse(401);
    });
    final interceptor = AuthInterceptor(
      tokens,
      authApi,
      retryDio: fakeDio(firestore),
    );
    api = FirestoreApi(fakeDio(firestore, interceptors: [interceptor]));
  });

  test('JWT is sent in header and refreshed after 401', () async {
    await api.list('users/a@b.ua/devices');
    expect(sentJwt, ['Bearer old-jwt', 'Bearer new-jwt']);
    expect(tokenServer.requests.single.data, contains('refresh_token'));
    expect(tokens.session?.idToken, 'new-jwt');
  });

  test('offline auto-login returns cached profile', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = ProfileCache(await SharedPreferences.getInstance());
    await cache.write(const UserProfileDto(email: 'a@b.ua', name: 'Андрій'));
    firestore.handler = (_) => const FakeResponse.offline();
    final repo = RemoteAuthRepository(
      authApi: FirebaseAuthApi(),
      firestore: api,
      tokens: tokens,
      cache: cache,
    );
    final user = await repo.getCurrentUser();
    expect(user?.name, 'Андрій');
  });

  group('FutureBuilder states on main screen', () {
    testWidgets('Loading → Success', (tester) async {
      final gate = Completer<void>();
      final app = TestApp(user: demoUser)..devices.gate = gate;
      await tester.pumpWidget(app.widget(AppRoutes.main));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Нічник'), findsOneWidget);
    });

    testWidgets('Error shows message and retry works', (tester) async {
      final app = TestApp(user: demoUser)
        ..devices.error = const NetworkException();
      await tester.pumpWidget(app.widget(AppRoutes.main));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('asyncErrorMessage')), findsOneWidget);
      expect(find.text('Нічник'), findsNothing);

      app.devices.error = null;
      await tapText(tester, 'Спробувати ще раз');
      expect(find.text('Нічник'), findsOneWidget);
    });

    testWidgets('failed change shows SnackBar, app keeps working', (
      tester,
    ) async {
      final app = TestApp(user: demoUser);
      await tester.pumpWidget(app.widget(AppRoutes.main));
      await tester.pumpAndSettle();

      app.devices.error = const AppException('Немає доступу до даних (403)');
      app.devices.failWrites = true;
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(find.text('Немає доступу до даних (403)'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    });
  });
}
