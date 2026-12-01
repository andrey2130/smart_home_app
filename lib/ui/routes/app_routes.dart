import 'package:go_router/go_router.dart';
import 'package:smart_home_app/di/app_dependencies.dart';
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

  // Екрани отримують лише абстракції з [AppDependencies] —
  // роутер не знає, звідки беруться дані.
  static GoRouter createRouter(
    AppDependencies deps, {
    String initialLocation = login,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: login,
          builder: (_, _) => LoginScreen(
            authRepository: deps.authRepository,
            networkService: deps.networkService,
          ),
          routes: [
            GoRoute(
              path: 'registration',
              builder: (_, _) => RegistrationScreen(
                authRepository: deps.authRepository,
                networkService: deps.networkService,
              ),
            ),
          ],
        ),
        GoRoute(
          path: main,
          builder: (_, _) => MainScreen(
            authRepository: deps.authRepository,
            deviceRepository: deps.deviceRepository,
            networkService: deps.networkService,
            sensorService: deps.sensorService,
          ),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (_, _) =>
                  UserProfileScreen(authRepository: deps.authRepository),
            ),
          ],
        ),
      ],
    );
  }
}
