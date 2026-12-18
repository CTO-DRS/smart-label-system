/// Rolling send rate over the last chunks (for the ETA estimate).
class QueueRate {
  final _samples = <(int, Duration)>[];
  void add(int units, Duration d) {
    _samples.add((units, d));
    if (_samples.length > 8) _samples.removeAt(0);
  }

  int get units => _samples.fold(0, (a, s) => a + s.$1);
  Duration get elapsed => _samples.fold(Duration.zero, (a, s) => a + s.$2);
}
