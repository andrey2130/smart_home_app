import 'package:smart_home_app/domain/errors.dart';

// Ліхтарик недоступний: інша платформа, немає спалаху, камера зайнята.
class FlashlightUnavailableException extends AppException {
  const FlashlightUnavailableException(
    super.message, {
    this.isPlatformUnsupported = false,
  });

  // true — платформа взагалі не підтримується (iOS, Web).
  final bool isPlatformUnsupported;
}

// Контракт апаратного ліхтарика. Застосунок не знає ні про плагін,
// ні про MethodChannel — лише про цей інтерфейс.
abstract interface class IFlashlightService {
  // Повертає новий стан: true — увімкнено.
  // Кидає [FlashlightUnavailableException].
  Future<bool> toggle();

  Future<void> turnOff();
}
