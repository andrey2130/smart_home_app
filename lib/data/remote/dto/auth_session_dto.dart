// Сесія Firebase Auth: JWT (idToken) для заголовка Authorization
// і refreshToken для отримання нового JWT, коли старий прострочився.
class AuthSessionDto {
  const AuthSessionDto({
    required this.email,
    required this.idToken,
    required this.refreshToken,
  });

  // Відповідь signUp / signInWithPassword (camelCase-ключі).
  factory AuthSessionDto.fromSignInJson(Map<String, Object?> json) =>
      AuthSessionDto(
        email: json['email']! as String,
        idToken: json['idToken']! as String,
        refreshToken: json['refreshToken']! as String,
      );

  // Відповідь securetoken /token (snake_case-ключі, без email).
  factory AuthSessionDto.fromRefreshJson(
    Map<String, Object?> json, {
    required String email,
  }) => AuthSessionDto(
    email: email,
    idToken: json['id_token']! as String,
    refreshToken: json['refresh_token']! as String,
  );

  // Формат локального збереження (secure storage).
  factory AuthSessionDto.fromJson(Map<String, Object?> json) => AuthSessionDto(
    email: json['email']! as String,
    idToken: json['idToken']! as String,
    refreshToken: json['refreshToken']! as String,
  );

  final String email;
  final String idToken;
  final String refreshToken;

  Map<String, Object?> toJson() => {
    'email': email,
    'idToken': idToken,
    'refreshToken': refreshToken,
  };
}
