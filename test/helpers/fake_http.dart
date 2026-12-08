import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHandler = FakeResponse Function(RequestOptions request);

// Відповідь «сервера» в тестах: статус і JSON-тіло.
class FakeResponse {
  const FakeResponse(this.status, [this.body = const <String, Object?>{}]);

  // Імітація відсутності інтернету.
  const FakeResponse.offline() : status = -1, body = null;

  final int status;
  final Object? body;
}

// Підміняє мережевий рівень dio: запити не йдуть в інтернет,
// а обробляються функцією [handler]. Усі запити зберігаються в [requests].
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  FakeHandler handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = handler(options);
    if (response.status < 0) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Failed host lookup',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(
  FakeHttpAdapter adapter, {
  List<Interceptor> interceptors = const [],
}) => Dio(BaseOptions(baseUrl: 'https://fake.api/'))
  ..httpClientAdapter = adapter
  ..interceptors.addAll(interceptors);

// Документ Firestore у форматі REST API.
Map<String, Object?> firestoreDevice(
  String id,
  String name, {
  bool on = true,
}) => {
  'name': 'projects/p/databases/(default)/documents/users/a@b.ua/devices/$id',
  'fields': {
    'name': {'stringValue': name},
    'room': {'stringValue': 'Кухня'},
    'type': {'stringValue': 'light'},
    'isOn': {'booleanValue': on},
  },
};
