// Базова помилка застосунку з повідомленням, зрозумілим користувачу.
// UI ловить саме її, не знаючи, звідки вона прийшла (БД, HTTP тощо).
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

// Сервер недосяжний: немає інтернету, таймаут або збій на боці сервера (5xx).
// Для таких помилок репозиторій може віддати дані з локального кешу.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Немає зʼєднання з сервером. Перевірте інтернет.',
  ]);
}
