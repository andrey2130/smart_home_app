import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/logic/devices/devices_cubit.dart';
import 'package:smart_home_app/ui/widgets/confirm_dialog.dart';
import 'package:smart_home_app/ui/widgets/device_form_sheet.dart';

// Показує форму пристрою, а результат передає в [DevicesCubit].
// UI відповідає лише за діалоги — дані змінює кубіт.
Future<void> openDeviceForm(BuildContext context, {Device? device}) async {
  final cubit = context.read<DevicesCubit>();
  final result = await showDeviceFormSheet(context, device: device);
  if (result == null || !context.mounted) return;

  switch ((result, device)) {
    case (DeviceFormSaved(:final draft), null):
      await cubit.add(draft);
    case (DeviceFormSaved(:final draft), final Device existing):
      await cubit.edit(existing, draft);
    case (DeviceFormDeleted(), final Device existing):
      final confirmed = await showConfirmDialog(
        context,
        title: 'Видалити пристрій?',
        message: '«${existing.name}» буде видалено без можливості відновлення.',
      );
      if (confirmed) await cubit.delete(existing);
    case (DeviceFormDeleted(), null):
      break;
  }
}
