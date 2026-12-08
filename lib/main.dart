import 'package:flutter/material.dart';
import 'package:smart_home_app/di/service_locator.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/smart_home_app.dart';

// Точка входу: ініціалізація DI-контейнера та автологін.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();

  // Автологін: якщо JWT-сесія збережена — одразу на головний екран,
  // навіть без інтернету (профіль береться з локального кешу).
  final session = sl<SessionCubit>();
  await session.restore();

  runApp(
    SmartHomeApp(
      session: session,
      router: AppRoutes.createRouter(
        initialLocation: session.user == null
            ? AppRoutes.login
            : AppRoutes.main,
      ),
    ),
  );
}
