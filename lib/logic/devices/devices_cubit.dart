import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/logic/devices/devices_state.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';

export 'package:smart_home_app/logic/devices/devices_state.dart';

// CRUD пристроїв поточного користувача. Кожна операція завершується
// новим станом [DevicesLoaded], на який реагує UI.
class DevicesCubit extends Cubit<DevicesState> {
  DevicesCubit(this._repository, this._session) : super(const DevicesLoading());

  final IDeviceRepository _repository;
  final SessionCubit _session;

  List<Device> get _devices => switch (state) {
    DevicesLoaded(:final devices) => devices,
    _ => const [],
  };

  String get _email => switch (_session.user) {
    final user? => user.email,
    null => throw const AuthException('Сесія завершилась. Увійдіть знову'),
  };

  Future<void> load() async {
    emit(const DevicesLoading());
    try {
      emit(DevicesLoaded(await _repository.getDevices(_email)));
    } on AppException catch (e) {
      emit(DevicesError(e));
    }
  }

  // Оптимістичне оновлення: перемикач змінюється одразу,
  // а якщо сервер відмовив — повертається назад.
  Future<void> toggle(Device device, {required bool isOn}) async {
    final updated = device.copyWith(isOn: isOn);
    emit(DevicesLoaded(_replace(updated)));
    try {
      await _repository.updateDevice(_email, updated);
    } on AppException catch (e) {
      emit(DevicesLoaded(_replace(device), notice: _error(e)));
    }
  }

  Future<void> add(DeviceDraft draft) => _guard(() async {
    final created = await _repository.addDevice(_email, draft);
    emit(
      DevicesLoaded([
        ..._devices,
        created,
      ], notice: DeviceNotice('Пристрій «${created.name}» додано')),
    );
  });

  Future<void> edit(Device device, DeviceDraft draft) => _guard(() async {
    final updated = device.copyWith(
      name: draft.name,
      room: draft.room,
      type: draft.type,
    );
    await _repository.updateDevice(_email, updated);
    emit(
      DevicesLoaded(
        _replace(updated),
        notice: const DeviceNotice('Зміни збережено'),
      ),
    );
  });

  Future<void> delete(Device device) => _guard(() async {
    await _repository.deleteDevice(_email, device.id);
    emit(
      DevicesLoaded(
        _devices.where((d) => d.id != device.id).toList(),
        notice: const DeviceNotice('Пристрій видалено'),
      ),
    );
  });

  // Помилка запиту не ламає список — лише показується повідомлення.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AppException catch (e) {
      emit(DevicesLoaded(_devices, notice: _error(e)));
    }
  }

  List<Device> _replace(Device device) => [
    for (final d in _devices) d.id == device.id ? device : d,
  ];

  DeviceNotice _error(AppException e) => DeviceNotice(e.message, isError: true);
}
