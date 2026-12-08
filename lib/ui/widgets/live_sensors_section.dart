import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/sensor_reading.dart';
import 'package:smart_home_app/logic/sensors/sensors_cubit.dart';
import 'package:smart_home_app/ui/presentation/type_ui.dart';
import 'package:smart_home_app/ui/widgets/adaptive_grid.dart';
import 'package:smart_home_app/ui/widgets/section_title.dart';
import 'package:smart_home_app/ui/widgets/sensor_tile.dart';

// Блок «Клімат»: показники сенсорів у реальному часі з [SensorsCubit].
class LiveSensorsSection extends StatelessWidget {
  const LiveSensorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorsCubit, SensorsState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title: 'Клімат', trailing: _statusLabel(state.status)),
          AdaptiveGrid(
            itemHeight: 84,
            minItemWidth: 170,
            children: [
              for (final type in SensorType.values)
                SensorTile(
                  type: type,
                  value: switch (state.latest[type]) {
                    final SensorReading r => type.format(r.value),
                    null => '—',
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _statusLabel(SensorConnectionStatus status) => switch (status) {
    SensorConnectionStatus.connected => 'MQTT ● онлайн',
    SensorConnectionStatus.connecting => 'MQTT ○ підключення…',
    SensorConnectionStatus.disconnected => 'MQTT ○ офлайн',
  };
}
