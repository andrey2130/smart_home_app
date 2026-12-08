import 'package:flashlight_plugin/flashlight_plugin.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';

// Адаптер власного плагіна flashlight_plugin до [IFlashlightService].
// Імпортується лише Dart-API плагіна; MethodChannel живе всередині нього.
class PluginFlashlightService implements IFlashlightService {
  const PluginFlashlightService();

  @override
  Future<bool> toggle() async {
    try {
      return await FlashlightPlugin.toggle();
    } on FlashlightException catch (e) {
      throw _map(e.error);
    }
  }

  @override
  Future<void> turnOff() async {
    try {
      await FlashlightPlugin.turnOff();
    } on FlashlightException {
      // Вимкнення «про всяк випадок» не повинно нічого ламати.
    }
  }

  static FlashlightUnavailableException _map(
    FlashlightError error,
  ) => switch (error) {
    FlashlightError.unsupportedPlatform => const FlashlightUnavailableException(
      'Ліхтарик працює лише на Android. '
      'На цій платформі функція не підтримується.',
      isPlatformUnsupported: true,
    ),
    FlashlightError.noFlash => const FlashlightUnavailableException(
      'На цьому пристрої немає спалаху.',
    ),
    FlashlightError.permissionDenied => const FlashlightUnavailableException(
      'Немає дозволу на керування ліхтариком.',
    ),
    FlashlightError.cameraUnavailable => const FlashlightUnavailableException(
      'Камера зайнята іншим застосунком. Спробуйте пізніше.',
    ),
    FlashlightError.unknown => const FlashlightUnavailableException(
      'Не вдалося перемкнути ліхтарик.',
    ),
  };
}
