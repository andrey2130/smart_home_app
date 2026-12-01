import 'package:dio/dio.dart';
import 'package:smart_home_app/data/remote/api_client.dart';
import 'package:smart_home_app/data/remote/dto/auth_session_dto.dart';
import 'package:smart_home_app/data/remote/firebase_config.dart';

// HTTP-клієнт Firebase Authentication REST API.
class FirebaseAuthApi {
  FirebaseAuthApi({Dio? authDio, Dio? tokenDio})
    : _auth = authDio ?? createDio(FirebaseConfig.authUrl),
      _token = tokenDio ?? createDio(FirebaseConfig.tokenUrl);

  final Dio _auth;
  final Dio _token;

  static const Map<String, String> _key = {'key': FirebaseConfig.apiKey};

  // POST accounts:signUp — створює акаунт і одразу повертає JWT.
  Future<AuthSessionDto> signUp(String email, String password) =>
      _signIn('accounts:signUp', email, password);

  // POST accounts:signInWithPassword — вхід за email і паролем.
  Future<AuthSessionDto> signIn(String email, String password) =>
      _signIn('accounts:signInWithPassword', email, password);

  // POST token — обмінює refreshToken на новий idToken.
  Future<AuthSessionDto> refresh(AuthSessionDto session) =>
      guardRequest(() async {
        final response = await _token.post<Map<String, Object?>>(
          'token',
          queryParameters: _key,
          data: {
            'grant_type': 'refresh_token',
            'refresh_token': session.refreshToken,
          },
          options: Options(contentType: Headers.formUrlEncodedContentType),
        );
        return AuthSessionDto.fromRefreshJson(
          response.data!,
          email: session.email,
        );
      });

  Future<AuthSessionDto> _signIn(String path, String email, String password) =>
      guardRequest(() async {
        final response = await _auth.post<Map<String, Object?>>(
          path,
          queryParameters: _key,
          data: {
            'email': email,
            'password': password,
            'returnSecureToken': true,
          },
        );
        return AuthSessionDto.fromSignInJson(response.data!);
      });
}
