import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/cached_device_repository.dart';
import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/local/token_storage.dart';
import 'package:smart_home_app/data/remote/api_client.dart';
import 'package:smart_home_app/data/remote/auth_interceptor.dart';
import 'package:smart_home_app/data/remote/firebase_auth_api.dart';
import 'package:smart_home_app/data/remote/firebase_config.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/data/remote/remote_auth_repository.dart';
import 'package:smart_home_app/data/remote/remote_device_repository.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';

// Збирає мережеві (Firebase REST) реалізації репозиторіїв.
// Результат — ті самі інтерфейси, що й у локальної версії з Лаб. №3.
typedef Repositories = ({IAuthRepository auth, IDeviceRepository devices});

Repositories createRemoteRepositories(SharedPreferences prefs) {
  const tokens = SecureTokenStorage();
  final authApi = FirebaseAuthApi();
  final firestore = FirestoreApi(
    createDio(
      FirebaseConfig.firestoreUrl,
      interceptors: [AuthInterceptor(tokens, authApi)],
    ),
  );

  return (
    auth: RemoteAuthRepository(
      authApi: authApi,
      firestore: firestore,
      tokens: tokens,
      cache: ProfileCache(prefs),
    ),
    devices: CachedDeviceRepository(
      RemoteDeviceRepository(firestore),
      DeviceCache(prefs),
    ),
  );
}
