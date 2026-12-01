import 'dart:io';

import 'package:dio/dio.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';

// Перекладає будь-яку помилку HTTP-запиту у зрозуміле користувачу
// повідомлення. Жоден статус, відмінний від 2xx, не «вбиває» застосунок.
abstract final class ApiErrorMapper {
  // Коди помилок Firebase Auth → текст для користувача.
  static const Map<String, String> _authCodes = {
    'EMAIL_EXISTS': 'Користувач з таким email вже існує',
    'INVALID_LOGIN_CREDENTIALS': 'Невірний email або пароль',
    'INVALID_PASSWORD': 'Невірний email або пароль',
    'EMAIL_NOT_FOUND': 'Невірний email або пароль',
    'USER_DISABLED': 'Акаунт заблоковано',
    'WEAK_PASSWORD': 'Пароль занадто простий',
    'TOO_MANY_ATTEMPTS_TRY_LATER': 'Забагато спроб. Спробуйте пізніше',
    'TOKEN_EXPIRED': 'Сесія завершилась. Увійдіть знову',
    'INVALID_REFRESH_TOKEN': 'Сесія завершилась. Увійдіть знову',
  };

  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is! DioException) {
      return const AppException('Сталася неочікувана помилка');
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const NetworkException(
        'Сервер не відповідає. Спробуйте пізніше.',
      ),
      DioExceptionType.connectionError => const NetworkException(),
      DioExceptionType.badResponse => _fromResponse(error.response),
      DioExceptionType.cancel => const AppException('Запит скасовано'),
      DioExceptionType.badCertificate => const AppException(
        'Небезпечне зʼєднання з сервером',
      ),
      DioExceptionType.unknown =>
        error.error is SocketException
            ? const NetworkException()
            : const AppException('Сталася неочікувана помилка'),
    };
  }

  static AppException _fromResponse(Response<Object?>? response) {
    final status = response?.statusCode ?? 0;
    final code = _errorCode(response?.data);
    final authMessage = _authCodes[code];
    if (authMessage != null) return AuthException(authMessage);

    return switch (status) {
      400 => const AppException('Некоректний запит (400)'),
      401 => const AuthException('Сесія завершилась. Увійдіть знову'),
      403 => const AppException('Немає доступу до даних (403)'),
      404 => const AppException('Дані не знайдено (404)'),
      429 => const AppException('Забагато запитів. Спробуйте пізніше'),
      >= 500 => NetworkException('Сервер тимчасово недоступний ($status)'),
      _ => AppException('Помилка сервера ($status)'),
    };
  }

  // Тіло помилки Google API: {"error": {"message": "EMAIL_EXISTS", ...}}.
  // Повідомлення може мати хвіст: "WEAK_PASSWORD : Password should be...".
  static String? _errorCode(Object? data) {
    if (data is! Map) return null;
    final error = data['error'];
    if (error is! Map) return null;
    final message = error['message'];
    return message is String ? message.split(' ').first : null;
  }
}
