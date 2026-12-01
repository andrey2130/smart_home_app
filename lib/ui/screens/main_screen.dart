import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/widgets/async_error_view.dart';
import 'package:smart_home_app/ui/widgets/dashboard_app_bar.dart';
import 'package:smart_home_app/ui/widgets/device_dashboard.dart';
import 'package:smart_home_app/ui/widgets/live_sensors_section.dart';
import 'package:smart_home_app/ui/widgets/network_banner.dart';

typedef DashboardData = ({User user, List<Device> devices});

class MainScreen extends StatefulWidget {
  const MainScreen({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkService,
    required this.sensorService,
    super.key,
  });

  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final INetworkService networkService;
  final ISensorService sensorService;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Future створюється один раз (а не в build), інакше FutureBuilder
  // перезапускав би запит при кожній перебудові.
  late Future<DashboardData> _future = _load();

  Future<DashboardData> _load() async {
    final user = await widget.authRepository.getCurrentUser();
    if (user == null) {
      if (mounted) context.go(AppRoutes.login);
      throw const AuthException('Сесія завершилась. Увійдіть знову');
    }
    final devices = await widget.deviceRepository.getDevices(user.email);
    return (user: user, devices: devices);
  }

  void _reload() => setState(() {
    _future = _load();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DashboardData>(
      future: _future,
      builder: (context, snapshot) => Scaffold(
        appBar: DashboardAppBar(
          user: snapshot.data?.user,
          onProfileTap: () async {
            await context.push(AppRoutes.profile);
            _reload(); // дані профілю могли змінитись
          },
        ),
        body: SafeArea(
          child: Column(
            children: [
              NetworkBanner(
                networkService: widget.networkService,
                warnIfOfflineOnStart: true,
              ),
              Expanded(child: _buildBody(snapshot)),
            ],
          ),
        ),
      ),
    );
  }

  // Три стани запиту: Loading → Success або Error.
  Widget _buildBody(AsyncSnapshot<DashboardData> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    final data = snapshot.data;
    if (snapshot.hasError || data == null) {
      return AsyncErrorView(error: snapshot.error, onRetry: _reload);
    }
    return DeviceDashboard(
      // Новий ключ після перезавантаження скидає локальний стан списку.
      key: ObjectKey(data),
      user: data.user,
      initialDevices: data.devices,
      repository: widget.deviceRepository,
      header: LiveSensorsSection(sensorService: widget.sensorService),
    );
  }
}
