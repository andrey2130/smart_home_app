import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/widgets/async_error_view.dart';
import 'package:smart_home_app/ui/widgets/dashboard_app_bar.dart';
import 'package:smart_home_app/ui/widgets/device_dashboard.dart';
import 'package:smart_home_app/ui/widgets/network_banner.dart';

// Головний екран. Користувач береться з глобального [SessionCubit],
// тож після редагування профілю привітання оновлюється само.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    return Scaffold(
      appBar: DashboardAppBar(
        user: session.user,
        onProfileTap: () => context.push(AppRoutes.profile),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const NetworkBanner(warnIfOfflineOnStart: true),
            Expanded(
              child: switch (session.state) {
                SessionAuthenticated() => const DeviceDashboard(),
                SessionFailure(:final error) => AsyncErrorView(
                  error: error,
                  onRetry: session.restore,
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
    );
  }
}
