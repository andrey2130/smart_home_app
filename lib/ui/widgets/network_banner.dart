import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/logic/network/network_cubit.dart';
import 'package:smart_home_app/ui/theme/app_colors.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';

// Червона плашка вгорі екрана, поки немає інтернету.
// Стан мережі приходить з [NetworkCubit].
class NetworkBanner extends StatelessWidget {
  const NetworkBanner({super.key, this.warnIfOfflineOnStart = false});

  // Показати діалог, якщо мережі немає вже при відкритті екрана
  // (офлайн-автологін — режим обмеженої функціональності).
  final bool warnIfOfflineOnStart;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NetworkCubit, NetworkState>(
      listenWhen: (_, state) => warnIfOfflineOnStart && state.offlineAtStart,
      listener: (context, _) => _showOfflineDialog(context),
      builder: (context, state) => AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: state.isOnline
            ? const SizedBox(width: double.infinity)
            : const _OfflineStrip(),
      ),
    );
  }

  static Future<void> _showOfflineDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.wifi_off, color: AppColors.danger),
        title: const Text('Немає інтернету'),
        content: const Text(
          'Ви увійшли зі збереженої сесії в офлайн-режимі. '
          'Показники сенсорів недоступні, доки не відновиться зʼєднання.',
        ),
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

class _OfflineStrip extends StatelessWidget {
  const _OfflineStrip();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      key: Key('offlineBanner'),
      color: AppColors.danger,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.white),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Немає інтернету. Обмежений режим: '
                'дані сенсорів недоступні.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
