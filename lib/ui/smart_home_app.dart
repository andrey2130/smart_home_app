import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/theme/app_theme.dart';

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({required this.session, required this.router, super.key});

  final SessionCubit session;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: session,
      // Навігація реагує на зміну сесії: вхід → головний екран,
      // вихід → екран логіну. Екрани самі нікуди не переходять.
      child: BlocListener<SessionCubit, SessionState>(
        listenWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        listener: (_, state) => switch (state) {
          SessionAuthenticated() => router.go(AppRoutes.main),
          SessionUnauthenticated() => router.go(AppRoutes.login),
          _ => null,
        },
        child: MaterialApp.router(
          title: 'Smart Home',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
  }
}
