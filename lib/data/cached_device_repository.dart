import 'package:smart_home_app/data/local/local_cache.dart';
import 'package:smart_home_app/data/remote/dto/device_dto.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';

// Offline-First декоратор над будь-яким [IDeviceRepository]:
// 1. пробує мережу → при успіху зберігає список у локальний кеш;
// 2. немає мережі / сервер недоступний → віддає останні закешовані дані.
// UI не знає про кеш: він бачить той самий інтерфейс.
class CachedDeviceRepository implements IDeviceRepository {
  const CachedDeviceRepository(this._remote, this._cache);

  final IDeviceRepository _remote;
  final DeviceCache _cache;

  @override
  Future<List<Device>> getDevices(String ownerEmail) async {
    try {
      final devices = await _remote.getDevices(ownerEmail);
      await _cache.write(
        ownerEmail,
        devices.map(DeviceDto.fromEntity).toList(),
      );
      return devices;
    } on NetworkException {
      final cached = _cache.read(ownerEmail);
      // Кешу немає (перший запуск офлайн) — показуємо помилку.
      if (cached == null) rethrow;
      return [for (final dto in cached) dto.toEntity()];
    }
  }

  // Зміни потребують мережі (модифікація в офлайні не вимагається),
  // але після успіху кеш одразу оновлюється.
  @override
  Future<Device> addDevice(String ownerEmail, DeviceDraft draft) async {
    final device = await _remote.addDevice(ownerEmail, draft);
    await _updateCache(ownerEmail, (list) => [...list, device]);
    return device;
  }

  @override
  Future<void> updateDevice(String ownerEmail, Device device) async {
    await _remote.updateDevice(ownerEmail, device);
    await _updateCache(ownerEmail, (list) {
      return [for (final d in list) d.id == device.id ? device : d];
    });
  }

  @override
  Future<void> deleteDevice(String ownerEmail, String deviceId) async {
    await _remote.deleteDevice(ownerEmail, deviceId);
    await _updateCache(ownerEmail, (list) {
      return list.where((d) => d.id != deviceId).toList();
    });
  }

  Future<void> _updateCache(
    String ownerEmail,
    List<Device> Function(List<Device> devices) change,
  ) async {
    final cached = _cache.read(ownerEmail);
    if (cached == null) return;
    final updated = change([for (final dto in cached) dto.toEntity()]);
    await _cache.write(ownerEmail, updated.map(DeviceDto.fromEntity).toList());
  }
}
