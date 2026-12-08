import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/errors.dart';

// Одноразове повідомлення для SnackBar після CRUD-операції.
class DeviceNotice {
  const DeviceNotice(this.message, {this.isError = false});

  final String message;
  final bool isError;
}

// Стани списку пристроїв: Loading → Loaded або Error.
sealed class DevicesState {
  const DevicesState();
}

class DevicesLoading extends DevicesState {
  const DevicesLoading();
}

class DevicesLoaded extends DevicesState {
  DevicesLoaded(List<Device> devices, {this.notice})
    : devices = List.unmodifiable(devices);

  final List<Device> devices;

  // null — нічого не показувати (звичайне оновлення списку).
  final DeviceNotice? notice;

  int get activeCount => devices.where((d) => d.isOn).length;
}

class DevicesError extends DevicesState {
  const DevicesError(this.error);

  final AppException error;
}
