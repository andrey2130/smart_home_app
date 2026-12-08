// Стан мережі для банера «Немає інтернету».
class NetworkState {
  const NetworkState({this.isOnline = true, this.offlineAtStart = false});

  final bool isOnline;

  // true лише в першому стані після відкриття екрана без мережі
  // (офлайн-автологін) — тоді показується попередження.
  final bool offlineAtStart;
}
