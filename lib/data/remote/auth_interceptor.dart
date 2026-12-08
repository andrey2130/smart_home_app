import 'package:dio/dio.dart';
import 'package:smart_home_app/data/local/token_storage.dart';
import 'package:smart_home_app/data/remote/firebase_auth_api.dart';

// Token-based авторизація: додає JWT у заголовок кожного запиту до Firestore.
// Якщо сервер відповів 401 (токен прострочився) — оновлює токен
// через refreshToken і один раз повторює запит.
// QueuedInterceptor обробляє запити по черзі, тож токен оновиться лише раз.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._authApi, {Dio? retryDio})
    : _retryDio = retryDio ?? Dio();

  final ITokenStorage _tokens;
  final FirebaseAuthApi _authApi;

  // Окремий клієнт без interceptor-ів для повтору: виклик того самого Dio
  // всередині QueuedInterceptor заблокував би чергу запитів.
  final Dio _retryDio;

  static const String _retriedKey = 'auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final session = await _tokens.read();
    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.idToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final session = await _tokens.read();
    final canRetry =
        err.response?.statusCode == 401 &&
        options.extra[_retriedKey] != true &&
        session != null;
    if (!canRetry) return handler.next(err);

    try {
      final refreshed = await _authApi.refresh(session);
      await _tokens.save(refreshed);
      options
        ..extra[_retriedKey] = true
        ..headers['Authorization'] = 'Bearer ${refreshed.idToken}';
      handler.resolve(await _retryDio.fetch<Object?>(options));
    } on Object {
      // Оновити не вдалося — віддаємо початкову помилку 401.
      handler.next(err);
    }
  }
}
