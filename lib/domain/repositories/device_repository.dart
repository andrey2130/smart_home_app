import 'package:smart_home_app/domain/entities/device.dart';

export 'package:smart_home_app/domain/errors.dart';

// Контракт CRUD-операцій з пристроями користувача.
// Реалізації кидають [AppException] з повідомленням для користувача.
abstract interface class IDeviceRepository {
  Future<List<Device>> getDevices(String ownerEmail);

  Future<Device> addDevice(String ownerEmail, DeviceDraft draft);

  Future<void> updateDevice(String ownerEmail, Device device);

  Future<void> deleteDevice(String ownerEmail, String deviceId);
}
