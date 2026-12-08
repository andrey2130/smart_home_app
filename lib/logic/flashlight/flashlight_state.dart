// Стан ліхтарика (пасхалка в профілі).
sealed class FlashlightState {
  const FlashlightState();
}

class FlashlightReady extends FlashlightState {
  const FlashlightReady({this.isOn = false});

  final bool isOn;
}

// Спроба перемкнути не вдалася — UI показує попередження.
class FlashlightUnavailable extends FlashlightState {
  const FlashlightUnavailable(
    this.message, {
    this.isPlatformUnsupported = false,
  });

  final String message;
  final bool isPlatformUnsupported;
}
