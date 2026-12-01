import 'package:dio/dio.dart';
import 'package:smart_home_app/data/remote/api_client.dart';

typedef JsonMap = Map<String, Object?>;

// Тонкий HTTP-клієнт Cloud Firestore REST API.
// Кожен метод загорнутий у [guardRequest] — помилки стають AppException.
class FirestoreApi {
  const FirestoreApi(this._dio);

  final Dio _dio;

  // GET документа: users/a@b.ua
  Future<JsonMap> get(String path) => guardRequest(() async {
    final response = await _dio.get<JsonMap>(path);
    return response.data!;
  });

  // GET колекції: users/a@b.ua/devices. Порожня колекція — без "documents".
  Future<List<JsonMap>> list(String path) => guardRequest(() async {
    final response = await _dio.get<JsonMap>(
      path,
      queryParameters: {'pageSize': 300},
    );
    final documents = response.data?['documents'] as List<Object?>? ?? [];
    return documents.cast<JsonMap>();
  });

  // POST у колекцію: сервер сам генерує id документа.
  Future<JsonMap> create(String collectionPath, JsonMap body) =>
      guardRequest(() async {
        final response = await _dio.post<JsonMap>(collectionPath, data: body);
        return response.data!;
      });

  // PATCH документа: створює або повністю оновлює його поля.
  Future<JsonMap> upsert(String path, JsonMap body) => guardRequest(() async {
    final response = await _dio.patch<JsonMap>(path, data: body);
    return response.data!;
  });

  // DELETE документа.
  Future<void> delete(String path) =>
      guardRequest(() => _dio.delete<void>(path));
}
