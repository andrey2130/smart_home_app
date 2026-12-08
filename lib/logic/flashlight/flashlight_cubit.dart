import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/services/flashlight_service.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_state.dart';

export 'package:smart_home_app/logic/flashlight/flashlight_state.dart';

// Перемикає ліхтарик через [IFlashlightService].
// Помилки (iOS, немає спалаху) стають станом, а не крешем.
class FlashlightCubit extends Cubit<FlashlightState> {
  FlashlightCubit(this._service) : super(const FlashlightReady());

  final IFlashlightService _service;
  bool _isBusy = false;

  bool get isOn => switch (state) {
    FlashlightReady(:final isOn) => isOn,
    FlashlightUnavailable() => false,
  };

  Future<void> toggle() async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      final isOn = await _service.toggle();
      if (!isClosed) emit(FlashlightReady(isOn: isOn));
    } on FlashlightUnavailableException catch (e) {
      if (isClosed) return;
      emit(
        FlashlightUnavailable(
          e.message,
          isPlatformUnsupported: e.isPlatformUnsupported,
        ),
      );
    } finally {
      _isBusy = false;
    }
  }

  // Екран закрито — не лишаємо ліхтарик увімкненим без кнопки вимкнення.
  @override
  Future<void> close() async {
    if (isOn) await _service.turnOff();
    return super.close();
  }
}
