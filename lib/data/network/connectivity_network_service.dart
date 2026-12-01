import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:smart_home_app/domain/services/network_service.dart';

// Реалізація [INetworkService] на connectivity_plus.
class ConnectivityNetworkService implements INetworkService {
  ConnectivityNetworkService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async =>
      _hasConnection(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_hasConnection).distinct();

  static bool _hasConnection(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
