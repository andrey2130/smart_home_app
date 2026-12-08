import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_cubit.dart';
import 'package:smart_home_app/ui/theme/app_colors.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';

// Реагує на стан ліхтарика: SnackBar при перемиканні,
// діалог-попередження, якщо платформа чи пристрій не підтримують його.
class FlashlightListener extends StatelessWidget {
  const FlashlightListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashlightCubit, FlashlightState>(
      listener: (context, state) => switch (state) {
        FlashlightReady(:final isOn) => showAppSnackBar(
          context,
          isOn ? 'Ліхтарик увімкнено' : 'Ліхтарик вимкнено',
        ),
        FlashlightUnavailable() => _showUnavailable(context, state),
      },
      child: child,
    );
  }

  static Future<void> _showUnavailable(
    BuildContext context,
    FlashlightUnavailable state,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.flashlight_off, color: AppColors.danger),
        title: Text(
          state.isPlatformUnsupported
              ? 'Платформа не підтримується'
              : 'Ліхтарик недоступний',
        ),
        content: Text(state.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }
}
