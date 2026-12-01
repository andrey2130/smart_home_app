import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/local/token_storage.dart';
import 'package:smart_home_app/data/remote/dto/auth_session_dto.dart';
import 'package:smart_home_app/data/remote/dto/user_profile_dto.dart';
import 'package:smart_home_app/data/remote/firebase_auth_api.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/validators.dart';

// Мережева реалізація [IAuthRepository]: акаунт — Firebase Auth (JWT),
// профіль — документ users/{email} у Firestore, копія профілю — у кеші.
class RemoteAuthRepository implements IAuthRepository {
  const RemoteAuthRepository({
    required this._authApi,
    required this._firestore,
    required this._tokens,
    required this._cache,
  });

  final FirebaseAuthApi _authApi;
  final FirestoreApi _firestore;
  final ITokenStorage _tokens;
  final ProfileCache _cache;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final error =
        Validators.name(name) ??
        Validators.email(email) ??
        Validators.password(password);
    if (error != null) throw AuthException(error);

    final session = await _authApi.signUp(_normalize(email), password);
    await _tokens.save(session);
    final profile = UserProfileDto(email: session.email, name: name.trim());
    return _saveProfile(profile);
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final session = await _authApi.signIn(_normalize(email), password);
    await _tokens.save(session);
    return _loadProfile(session);
  }

  // Автологін: сесія є локально → пробуємо оновити профіль з сервера,
  // а без інтернету повертаємо закешований профіль.
  @override
  Future<User?> getCurrentUser() async {
    final session = await _tokens.read();
    if (session == null) return null;
    try {
      return await _loadProfile(session);
    } on AuthException {
      // Токен відкликано і оновити його не вдалося — сесія недійсна.
      await logout();
      return null;
    } on AppException {
      // Немає мережі чи інша помилка сервера — автологін не блокуємо.
      return _cachedProfile(session);
    }
  }

  @override
  Future<User> updateProfile(ProfileDraft draft) async {
    final error =
        Validators.name(draft.name) ??
        Validators.phone(draft.phone) ??
        Validators.address(draft.address);
    if (error != null) throw AuthException(error);

    final session = await _tokens.read();
    if (session == null) throw const AuthException('Сесія завершилась');

    final phone = Validators.normalizePhone(draft.phone);
    final address = draft.address?.trim() ?? '';
    return _saveProfile(
      UserProfileDto(
        email: session.email,
        name: draft.name.trim(),
        phone: phone.isEmpty ? null : phone,
        address: address.isEmpty ? null : address,
      ),
    );
  }

  @override
  Future<void> logout() async {
    await _tokens.clear();
    await _cache.clear();
  }

  Future<User> _loadProfile(AuthSessionDto session) async {
    final document = await _firestore.get(_path(session.email));
    final profile = UserProfileDto.fromFirestore(document);
    await _cache.write(profile);
    return profile.toEntity();
  }

  Future<User> _saveProfile(UserProfileDto profile) async {
    await _firestore.upsert(_path(profile.email), profile.toFirestore());
    await _cache.write(profile);
    return profile.toEntity();
  }

  // Кешу немає — показуємо хоча б email, щоб не блокувати вхід.
  User _cachedProfile(AuthSessionDto session) {
    final cached = _cache.read();
    if (cached != null && cached.email == session.email) {
      return cached.toEntity();
    }
    return User(name: session.email.split('@').first, email: session.email);
  }

  String _path(String email) => 'users/$email';

  String _normalize(String email) => email.trim().toLowerCase();
}
