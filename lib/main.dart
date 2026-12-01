import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/mqtt/mqtt_sensor_service.dart';
import 'package:smart_home_app/data/network/connectivity_network_service.dart';
import 'package:smart_home_app/di/app_dependencies.dart';
import 'package:smart_home_app/di/remote_dependencies.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/theme/app_theme.dart';

// Точка складання залежностей (composition root): лише тут
// вибираються конкретні реалізації. Лаб. №5: локальні репозиторії
// (PrefsAuthRepository, PrefsDeviceRepository) замінено на мережеві
// (Firebase REST) — код UI при цьому не змінювався.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final repositories = createRemoteRepositories(prefs);

  final deps = AppDependencies(
    authRepository: repositories.auth,
    deviceRepository: repositories.devices,
    networkService: ConnectivityNetworkService(),
    sensorService: MqttSensorService(),
  );

  // Автологін: якщо JWT-сесія збережена — одразу на головний екран,
  // навіть без інтернету (профіль береться з локального кешу).
  final user = await deps.authRepository.getCurrentUser();

  runApp(
    SmartHomeApp(
      router: AppRoutes.createRouter(
        deps,
        initialLocation: user == null ? AppRoutes.login : AppRoutes.main,
      ),
    ),
  );
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Home',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
