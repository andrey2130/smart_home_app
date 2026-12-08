import 'package:get_it/get_it.dart';
import 'package:smart_home_app/logic/auth/auth_form_cubit.dart';
import 'package:smart_home_app/logic/devices/devices_cubit.dart';
import 'package:smart_home_app/logic/devices/room_filter_cubit.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_cubit.dart';
import 'package:smart_home_app/logic/network/network_cubit.dart';
import 'package:smart_home_app/logic/profile/profile_cubit.dart';
import 'package:smart_home_app/logic/sensors/sensors_cubit.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';

// Шар бізнес-логіки. [SessionCubit] — один на весь застосунок,
// решта кубітів — factory: новий інстанс для кожного відкритого екрана,
// закривається разом з ним через BlocProvider.
// Залежності (репозиторії, сервіси) приходять лише з контейнера.
void registerLogicModule(GetIt sl) {
  sl
    ..registerLazySingleton(() => SessionCubit(sl()))
    ..registerFactory(() => AuthFormCubit(sl(), sl(), sl()))
    ..registerFactory(() => DevicesCubit(sl(), sl()))
    ..registerFactory(RoomFilterCubit.new)
    ..registerFactory(() => SensorsCubit(sl()))
    ..registerFactory(() => NetworkCubit(sl()))
    ..registerFactory(() => ProfileCubit(sl(), sl()))
    ..registerFactory(() => FlashlightCubit(sl()));
}
