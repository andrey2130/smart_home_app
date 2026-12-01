import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smart_home_app/domain/repositories/session_storage.dart';

// Сесія зберігається у захищеному сховищі ОС:
// iOS Keychain / Android Keystore, а не у відкритому shared_preferences.
class SecureSessionStorage implements ISessionStorage {
  const SecureSessionStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const String _key = 'auth.session';

  @override
  Future<String?> readSession() => _storage.read(key: _key);

  @override
  Future<void> saveSession(String email) =>
      _storage.write(key: _key, value: email);

  @override
  Future<void> clearSession() => _storage.delete(key: _key);
}
