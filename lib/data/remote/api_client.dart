import 'package:dio/dio.dart';
import 'package:smart_home_app/data/remote/api_error_mapper.dart';

// Фабрика HTTP-клієнтів з однаковими таймаутами та JSON за замовчуванням.
Dio createDio(String baseUrl, {List<Interceptor> interceptors = const []}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  )..interceptors.addAll(interceptors);
}

// Обгортка для кожного виклику API: будь-яка помилка мережі чи статус
// не 2xx перетворюється на [AppException] з текстом для користувача.
Future<T> guardRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on Object catch (error) {
    throw ApiErrorMapper.map(error);
  }
}
