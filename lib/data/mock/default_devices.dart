import 'package:smart_home_app/domain/entities/device.dart';

// Стартовий набір пристроїв для нового користувача.
abstract final class DefaultDevices {
  static const List<Device> values = [
    Device(
      id: 'default-1',
      name: 'Головне світло',
      room: 'Вітальня',
      type: DeviceType.light,
      isOn: true,
    ),
    Device(
      id: 'default-2',
      name: 'Кондиціонер',
      room: 'Вітальня',
      type: DeviceType.climate,
      isOn: false,
    ),
    Device(
      id: 'default-3',
      name: 'Розумна розетка',
      room: 'Кухня',
      type: DeviceType.socket,
      isOn: true,
    ),
    Device(
      id: 'default-4',
      name: 'Дверний замок',
      room: 'Коридор',
      type: DeviceType.lock,
      isOn: true,
    ),
  ];
}
