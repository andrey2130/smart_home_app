import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/local/prefs_auth_repository.dart';
import 'package:smart_home_app/data/local/prefs_device_repository.dart';
import 'package:smart_home_app/data/local/secure_session_storage.dart';
import 'package:smart_home_app/data/mqtt/mqtt_sensor_service.dart';
import 'package:smart_home_app/data/network/connectivity_network_service.dart';
import 'package:smart_home_app/di/app_dependencies.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/theme/app_theme.dart';

// Точка складання залежностей (composition root): лише тут
// вибираються конкретні реалізації. Щоб перейти на REST API чи інший
// IoT-протокол, достатньо підставити інші класи в AppDependencies.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const latency = Duration(milliseconds: 600);

  final deps = AppDependencies(
    authRepository: PrefsAuthRepository(
      prefs,
      const SecureSessionStorage(),
      latency: latency,
    ),
    deviceRepository: PrefsDeviceRepository(prefs, latency: latency),
    networkService: ConnectivityNetworkService(),
    sensorService: MqttSensorService(),
  );

  // Автологін: якщо сесія збережена — одразу на головний екран,
  // навіть без інтернету (тоді там буде попередження про офлайн).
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
