import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/logic/devices/devices_cubit.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';
import 'package:smart_home_app/ui/widgets/async_error_view.dart';
import 'package:smart_home_app/ui/widgets/dashboard_content.dart';
import 'package:smart_home_app/ui/widgets/device_form_flow.dart';
import 'package:smart_home_app/ui/widgets/live_sensors_section.dart';

// Список пристроїв: перемальовується на кожен новий [DevicesState].
// Віджет лише передає дії користувача в [DevicesCubit].
class DeviceDashboard extends StatelessWidget {
  const DeviceDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DevicesCubit, DevicesState>(
      listenWhen: (_, state) => state is DevicesLoaded && state.notice != null,
      listener: (context, state) {
        if (state case DevicesLoaded(notice: final notice?)) {
          showAppSnackBar(context, notice.message, isError: notice.isError);
        }
      },
      builder: (context, state) => switch (state) {
        DevicesLoading() => const Center(child: CircularProgressIndicator()),
        DevicesError(:final error) => AsyncErrorView(
          error: error,
          onRetry: context.read<DevicesCubit>().load,
        ),
        DevicesLoaded() => _LoadedView(state),
      },
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView(this.state);

  final DevicesLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DevicesCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openDeviceForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Додати'),
      ),
      body: DashboardContent(
        header: const LiveSensorsSection(),
        devices: state.devices,
        activeCount: state.activeCount,
        onToggle: (device, isOn) => cubit.toggle(device, isOn: isOn),
        onEdit: (device) => openDeviceForm(context, device: device),
      ),
    );
  }
}
