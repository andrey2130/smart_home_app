import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/ui/theme/app_colors.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';

// Червона плашка вгорі екрана, поки немає інтернету.
// Слухає [INetworkService] у реальному часі.
class NetworkBanner extends StatefulWidget {
  const NetworkBanner({
    required this.networkService,
    super.key,
    this.warnIfOfflineOnStart = false,
  });

  final INetworkService networkService;

  // Показати діалог, якщо мережі немає вже при відкритті екрана
  // (офлайн-автологін — режим обмеженої функціональності).
  final bool warnIfOfflineOnStart;

  @override
  State<NetworkBanner> createState() => _NetworkBannerState();
}

class _NetworkBannerState extends State<NetworkBanner> {
  bool _isOnline = true;
  StreamSubscription<bool>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.networkService.onStatusChanged.listen(_update);
    unawaited(_checkOnStart());
  }

  Future<void> _checkOnStart() async {
    final isOnline = await widget.networkService.isOnline();
    _update(isOnline);
    if (isOnline || !widget.warnIfOfflineOnStart || !mounted) return;
    await showDialog<void>(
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

  void _update(bool isOnline) {
    if (mounted && isOnline != _isOnline) {
      setState(() => _isOnline = isOnline);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: _isOnline
          ? const SizedBox(width: double.infinity)
          : const ColoredBox(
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
            ),
    );
  }
}
