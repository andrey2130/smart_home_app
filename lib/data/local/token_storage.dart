import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smart_home_app/data/remote/dto/auth_session_dto.dart';

// Контракт зберігання JWT-сесії (для тестів підставляється in-memory версія).
abstract interface class ITokenStorage {
  Future<AuthSessionDto?> read();

  Future<void> save(AuthSessionDto session);

  Future<void> clear();
}

// Токени зберігаються у захищеному сховищі ОС (Keychain / Keystore).
class SecureTokenStorage implements ITokenStorage {
  const SecureTokenStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const String _key = 'auth.firebase_session';

  @override
  Future<AuthSessionDto?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    return AuthSessionDto.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<void> save(AuthSessionDto session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
