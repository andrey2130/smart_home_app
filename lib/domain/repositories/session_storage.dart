// Контракт зберігання сесії (токена) авторизованого користувача.
abstract interface class ISessionStorage {
  Future<String?> readSession();

  Future<void> saveSession(String email);

  Future<void> clearSession();
}
