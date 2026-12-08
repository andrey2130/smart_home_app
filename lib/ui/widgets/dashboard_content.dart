import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/device.dart';
import 'package:smart_home_app/logic/devices/room_filter_cubit.dart';
import 'package:smart_home_app/ui/theme/app_colors.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/adaptive_grid.dart';
import 'package:smart_home_app/ui/widgets/device_card.dart';
import 'package:smart_home_app/ui/widgets/responsive_center.dart';
import 'package:smart_home_app/ui/widgets/room_filter_bar.dart';
import 'package:smart_home_app/ui/widgets/section_title.dart';

// Вміст головного екрана: блок сенсорів, фільтр кімнат і сітка пристроїв.
// Вибрана кімната — у [RoomFilterCubit].
class DashboardContent extends StatelessWidget {
  const DashboardContent({
    required this.header,
    required this.devices,
    required this.activeCount,
    required this.onToggle,
    required this.onEdit,
    super.key,
  });

  // Верхній блок — показники сенсорів у реальному часі.
  final Widget header;
  final List<Device> devices;
  final int activeCount;
  final void Function(Device device, bool isOn) onToggle;
  final ValueChanged<Device> onEdit;

  @override
  Widget build(BuildContext context) {
    const allRooms = RoomFilterCubit.allRooms;
    final room = context.watch<RoomFilterCubit>().state;
    final visible = devices
        .where((d) => room == allRooms || d.room == room)
        .toList();

    return ListView(
      // Нижній відступ, щоб FAB не перекривав останні картки.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl * 3,
      ),
      children: [
        ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpacing.lg),
              SectionTitle(
                title: 'Пристрої',
                trailing: '$activeCount з ${devices.length} активні',
              ),
              RoomFilterBar(
                rooms: const [allRooms, ...DeviceRooms.values],
                selected: room,
                onSelected: context.read<RoomFilterCubit>().select,
              ),
              const SizedBox(height: AppSpacing.md),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    'Тут ще немає пристроїв.\nНатисніть «Додати».',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                AdaptiveGrid(
                  itemHeight: 150,
                  children: [
                    for (final device in visible)
                      DeviceCard(
                        key: ValueKey(device.id),
                        device: device,
                        onToggle: (isOn) => onToggle(device, isOn),
                        onTap: () => onEdit(device),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
