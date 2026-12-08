import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/device_repository.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';
import 'package:smart_home_app/ui/widgets/confirm_dialog.dart';
import 'package:smart_home_app/ui/widgets/dashboard_content.dart';
import 'package:smart_home_app/ui/widgets/device_form_sheet.dart';

// Стан Success головного екрана: список пристроїв і CRUD-операції.
// Кожна операція захищена від помилок мережі — застосунок не падає,
// а показує повідомлення.
class DeviceDashboard extends StatefulWidget {
  const DeviceDashboard({
    required this.user,
    required this.initialDevices,
    required this.repository,
    required this.header,
    super.key,
  });

  final User user;
  final List<Device> initialDevices;
  final IDeviceRepository repository;
  final Widget header;

  @override
  State<DeviceDashboard> createState() => _DeviceDashboardState();
}

class _DeviceDashboardState extends State<DeviceDashboard> {
  late List<Device> _devices = widget.initialDevices;

  IDeviceRepository get _repo => widget.repository;
  String get _email => widget.user.email;

  // Виконує запит; при помилці показує SnackBar і повертає false.
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
      return false;
    }
  }

  Future<void> _toggle(Device device, bool isOn) async {
    final updated = device.copyWith(isOn: isOn);
    setState(() => _replace(updated));
    final ok = await _run(() => _repo.updateDevice(_email, updated));
    // Сервер не прийняв зміну — повертаємо перемикач назад.
    if (!ok && mounted) setState(() => _replace(device));
  }

  Future<void> _openForm({Device? device}) async {
    final result = await showDeviceFormSheet(context, device: device);
    if (result == null || !mounted) return;

    switch ((result, device)) {
      case (DeviceFormSaved(:final draft), null):
        await _run(() async {
          final created = await _repo.addDevice(_email, draft);
          setState(() => _devices = [..._devices, created]);
          _notify('Пристрій «${created.name}» додано');
        });
      case (DeviceFormSaved(:final draft), final Device existing):
        final updated = existing.copyWith(
          name: draft.name,
          room: draft.room,
          type: draft.type,
        );
        await _run(() async {
          await _repo.updateDevice(_email, updated);
          setState(() => _replace(updated));
          _notify('Зміни збережено');
        });
      case (DeviceFormDeleted(), final Device existing):
        await _delete(existing);
      case (DeviceFormDeleted(), null):
        break;
    }
  }

  Future<void> _delete(Device device) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити пристрій?',
      message: '«${device.name}» буде видалено без можливості відновлення.',
    );
    if (!confirmed) return;
    await _run(() async {
      await _repo.deleteDevice(_email, device.id);
      setState(() {
        _devices = _devices.where((d) => d.id != device.id).toList();
      });
      _notify('Пристрій видалено');
    });
  }

  void _replace(Device device) {
    _devices = [for (final d in _devices) d.id == device.id ? device : d];
  }

  void _notify(String message) {
    if (mounted) showAppSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Додати'),
      ),
      body: DashboardContent(
        header: widget.header,
        devices: _devices,
        onToggle: _toggle,
        onEdit: (device) => _openForm(device: device),
      ),
    );
  }
}
