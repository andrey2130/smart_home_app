import 'package:get_it/get_it.dart';
import 'package:smart_home_app/data/cached_device_repository.dart';
import 'package:smart_home_app/data/device/plugin_flashlight_service.dart';
import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/local/token_storage.dart';
import 'package:smart_home_app/data/mqtt/mqtt_sensor_service.dart';
import 'package:smart_home_app/data/network/connectivity_network_service.dart';
import 'package:smart_home_app/data/remote/api_client.dart';
import 'package:smart_home_app/data/remote/auth_interceptor.dart';
import 'package:smart_home_app/data/remote/firebase_auth_api.dart';
import 'package:smart_home_app/data/remote/firebase_config.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/data/remote/remote_auth_repository.dart';
import 'package:smart_home_app/data/remote/remote_device_repository.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';

// Шар даних: API-клієнти, кеші, репозиторії та сервіси.
// Усе — lazy singleton: інстанс створюється при першому зверненні
// і живе весь життєвий цикл застосунку.
// SharedPreferences має бути зареєстрований заздалегідь.
void registerDataModule(GetIt sl) {
  sl
    ..registerLazySingleton<ITokenStorage>(SecureTokenStorage.new)
    ..registerLazySingleton(FirebaseAuthApi.new)
    ..registerLazySingleton(
      () => FirestoreApi(
        createDio(
          FirebaseConfig.firestoreUrl,
          interceptors: [AuthInterceptor(sl(), sl())],
        ),
      ),
    )
    ..registerLazySingleton(() => ProfileCache(sl()))
    ..registerLazySingleton(() => DeviceCache(sl()))
    ..registerLazySingleton<IAuthRepository>(
      () => RemoteAuthRepository(
        authApi: sl(),
        firestore: sl(),
        tokens: sl(),
        cache: sl(),
      ),
    )
    ..registerLazySingleton<IDeviceRepository>(
      () => CachedDeviceRepository(RemoteDeviceRepository(sl()), sl()),
    )
    ..registerLazySingleton<INetworkService>(ConnectivityNetworkService.new)
    ..registerLazySingleton<ISensorService>(MqttSensorService.new)
    ..registerLazySingleton<IFlashlightService>(PluginFlashlightService.new);
}
