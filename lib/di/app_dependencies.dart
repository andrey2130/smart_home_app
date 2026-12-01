import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/domain/services/sensor_service.dart';

// Набір залежностей застосунку. Містить лише абстракції —
// конкретні реалізації підставляються в main.dart (або фейки в тестах).
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkService,
    required this.sensorService,
  });

  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final INetworkService networkService;
  final ISensorService sensorService;
}
