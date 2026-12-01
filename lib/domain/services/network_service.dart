// Контракт моніторингу мережі. UI не знає про connectivity_plus.
abstract interface class INetworkService {
  // Разова перевірка: чи є зараз підключення.
  Future<bool> isOnline();

  // Потік змін стану: true — онлайн, false — офлайн.
  Stream<bool> get onStatusChanged;
}
