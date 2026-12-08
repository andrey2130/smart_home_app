import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/di/service_locator.dart';
import 'package:smart_home_app/logic/auth/auth_form_cubit.dart';
import 'package:smart_home_app/logic/devices/devices_cubit.dart';
import 'package:smart_home_app/logic/devices/room_filter_cubit.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_cubit.dart';
import 'package:smart_home_app/logic/network/network_cubit.dart';
import 'package:smart_home_app/logic/profile/profile_cubit.dart';
import 'package:smart_home_app/logic/sensors/sensors_cubit.dart';
import 'package:smart_home_app/ui/screens/login_screen.dart';
import 'package:smart_home_app/ui/screens/main_screen.dart';
import 'package:smart_home_app/ui/screens/registration_screen.dart';
import 'package:smart_home_app/ui/screens/user_profile_screen.dart';

abstract final class AppRoutes {
  static const String login = '/login';
  static const String registration = '/login/registration';
  static const String main = '/main';
  static const String profile = '/main/profile';

  static const List<String> all = [login, registration, main, profile];

  // Кожен екран отримує свої кубіти з DI-контейнера. BlocProvider
  // закриває їх, коли екран зникає зі стеку навігації.
  static GoRouter createRouter({String initialLocation = login}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: login,
          builder: (_, _) => _withAuthForm(const LoginScreen()),
          routes: [
            GoRoute(
              path: 'registration',
              builder: (_, _) => _withAuthForm(const RegistrationScreen()),
            ),
          ],
        ),
        GoRoute(
          path: main,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<NetworkCubit>()..start()),
              BlocProvider(create: (_) => sl<SensorsCubit>()..start()),
              BlocProvider(create: (_) => sl<DevicesCubit>()..load()),
              BlocProvider(create: (_) => sl<RoomFilterCubit>()),
            ],
            child: const MainScreen(),
          ),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<ProfileCubit>()),
                  BlocProvider(create: (_) => sl<FlashlightCubit>()),
                ],
                child: const UserProfileScreen(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _withAuthForm(Widget screen) =>
      BlocProvider(create: (_) => sl<AuthFormCubit>(), child: screen);
}
