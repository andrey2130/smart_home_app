// Параметри Firebase-проєкту. Обидва значення публічні (не секрет):
// доступ до даних обмежують правила безпеки Firestore і JWT-токен.
// Взяти їх: Firebase Console → Project settings → General.
abstract final class FirebaseConfig {
  static const String apiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyDRRJ3MxAW7TKUIJNrHZlF4MDSxDgeLT1Q',
  );
  static const String projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'smart-home-ki302-duda',
  );

  // Firebase Authentication REST API (реєстрація, вхід).
  static const String authUrl = 'https://identitytoolkit.googleapis.com/v1/';

  // Оновлення простроченого ID-токена (JWT живе 1 годину).
  static const String tokenUrl = 'https://securetoken.googleapis.com/v1/';

  // Cloud Firestore REST API.
  static const String firestoreUrl =
      'https://firestore.googleapis.com/v1/projects/$projectId'
      '/databases/(default)/documents/';
}
