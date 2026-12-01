import 'package:smart_home_app/data/remote/dto/device_dto.dart';
import 'package:smart_home_app/data/remote/firestore_api.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';

// Мережева реалізація того самого [IDeviceRepository], що й локальна
// з Лаб. №3. Пристрої лежать у Firestore: users/{email}/devices/{id}.
class RemoteDeviceRepository implements IDeviceRepository {
  const RemoteDeviceRepository(this._api);

  final FirestoreApi _api;

  @override
  Future<List<Device>> getDevices(String ownerEmail) async {
    final documents = await _api.list(_collection(ownerEmail));
    return [
      for (final doc in documents) DeviceDto.fromFirestore(doc).toEntity(),
    ];
  }

  @override
  Future<Device> addDevice(String ownerEmail, DeviceDraft draft) async {
    final dto = DeviceDto(
      id: '',
      name: draft.name.trim(),
      room: draft.room,
      type: draft.type.name,
      isOn: false,
    );
    final created = await _api.create(
      _collection(ownerEmail),
      dto.toFirestore(),
    );
    return DeviceDto.fromFirestore(created).toEntity();
  }

  @override
  Future<void> updateDevice(String ownerEmail, Device device) => _api.upsert(
    '${_collection(ownerEmail)}/${device.id}',
    DeviceDto.fromEntity(device).toFirestore(),
  );

  @override
  Future<void> deleteDevice(String ownerEmail, String deviceId) =>
      _api.delete('${_collection(ownerEmail)}/$deviceId');

  String _collection(String ownerEmail) => 'users/$ownerEmail/devices';
}
