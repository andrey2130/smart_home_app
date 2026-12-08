import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/logic/network/network_state.dart';

export 'package:smart_home_app/logic/network/network_state.dart';

// Слухає [INetworkService] у реальному часі.
class NetworkCubit extends Cubit<NetworkState> {
  NetworkCubit(this._service) : super(const NetworkState());

  final INetworkService _service;
  StreamSubscription<bool>? _subscription;

  Future<void> start() async {
    _subscription = _service.onStatusChanged.listen(_update);
    final isOnline = await _service.isOnline();
    if (isClosed) return;
    emit(NetworkState(isOnline: isOnline, offlineAtStart: !isOnline));
  }

  void _update(bool isOnline) {
    if (isOnline != state.isOnline) emit(NetworkState(isOnline: isOnline));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
